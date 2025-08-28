#include "LuaBinding.h"



LuaBinding::LuaBinding()
{
	m_State.open_libraries(sol::lib::base, sol::lib::string, sol::lib::math, sol::lib::table, sol::lib::coroutine, sol::lib::os);

	// bind all functions here

	const std::string luaFolderPath = "lua";
	
	// Creates a game engine object to which we bind functions

	m_GameEngineLuaTable = m_State.create_named_table("GameEngine");
	CreateEventBindings();
	CreateInitializationFunctions();
	CreateDrawFunctions();
	CreateMiscFunctions();
	CreateDebugFunctions();
	CreateUserTypes();


	m_State.script_file(luaFolderPath + "/SpaceInvaders.lua");

	

}

void LuaBinding::ResolveTickEvents(float deltaTime)
{
	for (sol::function& eventFunction : m_TickEventQueue)
	{
		if (eventFunction.valid())
		{
			auto ret = eventFunction(deltaTime);
			if (!ret.valid())
			{
				sol::error err = ret;
				auto what = err.what();
			}
		}
	}
}

void LuaBinding::ResolveKeyPressedEvents(TCHAR key)
{
	for (sol::function& eventFunction : m_TickEventQueue)
	{
 		if (eventFunction.valid())
		{
			eventFunction(key);
		}
	}
}


void LuaBinding::ResolvePaintEvents()
{
	for (sol::function& eventFunction : m_PaintEventQueue)
	{
		if (eventFunction.valid())
		{
			auto ret = eventFunction();
			if (!ret.valid())
			{
				sol::error err = ret;
				auto t = err.what();
			}//
		}
		
	}
}



void LuaBinding::CreateEventBindings()
{

	m_GameEngineLuaTable.set_function("TickEventConnect", [this](sol::function function)
		{
			m_TickEventQueue.emplace_back(function);
		});

	m_GameEngineLuaTable.set_function("PaintEventConnect", [this](sol::function function)
		{
			m_PaintEventQueue.emplace_back(function);
		});
	m_GameEngineLuaTable.set_function("KeyPressedEventConnect", [this](sol::function function)
		{
			m_KeyPressedEventQueue.emplace_back(function);
		});
}

void LuaBinding::CreateInitializationFunctions()
{
	m_GameEngineLuaTable.set_function("SetWindowWidth", [this](double width)
		{
			GAME_ENGINE->SetWidth(width);
		});
	m_GameEngineLuaTable.set_function("SetWindowHeight", [this](double height)
		{
			GAME_ENGINE->SetWidth(height);
		});
	m_GameEngineLuaTable.set_function("SetFrameRate", [this](double FrameRate)
		{
			GAME_ENGINE->SetFrameRate(FrameRate);
		});
	m_GameEngineLuaTable.set_function("SetTitle", [this](const std::string& name)
		{
			GAME_ENGINE->SetTitle(std::wstring{ name.begin(), name.end() });
		});
}

void LuaBinding::CreateDrawFunctions()
{
	m_GameEngineLuaTable.set_function("SetColor", [this](double r, double g, double b)
		{
			GAME_ENGINE->SetColor(RGB(r, g, b));
		});
	m_GameEngineLuaTable.set_function("FillWindowRect", [this](const Color& color)
		{
			
			GAME_ENGINE->FillWindowRect(RGB(color.r, color.g, color.b));
		});
	m_GameEngineLuaTable.set_function("DrawRect", [this](double left, double top, double right, double bottom)
		{
			GAME_ENGINE->DrawRect(left, top, right, bottom);
		});
	m_GameEngineLuaTable.set_function("DrawLine", [this](double x1, double y1, double x2, double y2)
		{
			GAME_ENGINE->DrawLine(x1, y1, x2, y2);
		});
	m_GameEngineLuaTable.set_function("DrawOval", [this](double left, double top, double right, double bottom)
		{
			GAME_ENGINE->DrawOval(left, top, right, bottom);
		});
	m_GameEngineLuaTable.set_function("DrawArc", [this](double left, double top, double right, double bottom, double startdegree, double angle)
		{
			GAME_ENGINE->DrawArc(left, top, right, bottom, startdegree, angle);
		});
	m_GameEngineLuaTable.set_function("DrawRoundRect", [this](double left, double top, double right, double bottom, double radius)
		{
			GAME_ENGINE->DrawRoundRect(left, top, right, bottom, radius);
		});
	m_GameEngineLuaTable.set_function("FillRect", [this](double left, double top, double right, double bottom)
		{
			GAME_ENGINE->FillRect(left, top, right, bottom);
		});
	m_GameEngineLuaTable.set_function("DrawString", [this](double left, double top, double right, double bottom)
		{
			
		});
}

void LuaBinding::CreateMiscFunctions()
{
	m_GameEngineLuaTable.set_function("IsKeyDown", [this](char key)
		{
			return GAME_ENGINE->IsKeyDown(key);
		});
	m_GameEngineLuaTable.set_function("GetScreenWidth", [this]()
		{
			return GAME_ENGINE->GetWidth();
		});
	m_GameEngineLuaTable.set_function("GetScreenHeight", [this]()
		{
			return GAME_ENGINE->GetHeight();
		});
	m_State.set_function("run_coroutine", [&](sol::function f) {
		sol::thread runner_thread = sol::thread::create(m_State);
		sol::state_view runner_thread_state = runner_thread.state();
		sol::coroutine co(runner_thread_state, f);

		co();
		co();
		co();
		});
}

void LuaBinding::CreateDebugFunctions()
{
	m_GameEngineLuaTable.set_function("PrintDebugString", [=](const std::string& string)
	{
		std::string output = string + "\n";
		OutputDebugString(tstring(output.begin(), output.end()));
	});
}

void LuaBinding::CreateUserTypes()//
{
	// Color
	m_State.new_usertype<Color>("Color", sol::constructors<Color(int r, int g, int b)>(),
		"r", &Color::r,
		"g", &Color::g,
		"b", &Color::b
	);
	
	m_State.new_usertype<Rect>("Rect", sol::constructors<Rect(double left, double top, double right, double bottom)>(),
		"left", &Rect::left,
		"top", &Rect::top,
		"right", &Rect::right,
		"bottom", &Rect::bottom
	);

	m_State.new_usertype<Vector2>("Vector2", sol::constructors<Vector2(double x, double y)>(),
		"x", &Vector2::x,
		"y", &Vector2::y
	);

	m_State.new_usertype<Sprite>("Sprite", sol::constructors<Sprite(const std::string & texturePath, bool createAlphaChannel, Color AlphaColor)>(),
		"width", &Sprite::width,
		"height", &Sprite::height,
		"Draw", &Sprite::Draw,
		"DrawScaled", &Sprite::DrawScaled);

	m_State.new_usertype<AudioFile>("AudioFile", sol::constructors<AudioFile(const std::string & path, bool repeating)>(),
		"play", &AudioFile::Play,
		"stop", &AudioFile::Stop,
		"SetRepeating", &AudioFile::SetRepeating,
		"IsFinished", &AudioFile::IsPlaying);

	m_State.new_usertype<TypeWriter>("TypeWriter", sol::constructors<TypeWriter(const std::string & fontPath, Color color, double size)>(),
		"DrawString", &TypeWriter::DrawString);

	m_State.new_enum("InputKeys",
		"SPACE", Keys::SPACE,
		"ESCAPE", Keys::ESCAPE);

	


}
