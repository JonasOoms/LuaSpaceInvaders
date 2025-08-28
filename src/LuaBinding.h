#include "sol/sol.hpp"
#include "GameEngine.h"
#include <vector>

class LuaBinding final
{
public:
	LuaBinding();

	void ResolveTickEvents(float deltaTime);
	void ResolvePaintEvents();
	void ResolveKeyPressedEvents(TCHAR key);

	enum class Keys
	{
		SPACE = VK_SPACE,
		ESCAPE = VK_ESCAPE
	};

private:

	

	struct Color
	{
		int r{};
		int g{};
		int b{};
		Color(int r, int g, int b)
		{
			this->r = r;
			this->g = g;
			this->b = b;
		}
	};


	struct Rect
	{
		LONG    left;
		LONG    top;
		LONG    right;
		LONG    bottom;

		Rect(double left, double top, double right, double bottom)
		{
			this->left = left;
			this->top = top;
			this->right = right;
			this->bottom = bottom;
		}
	};

	struct Vector2
	{
		double x{};
		double y{};

		Vector2(double x, double y)
		{
			this->x = x;
			this->y = y;
		}

	};

	struct AudioFile
	{
		AudioFile(const std::string& path, bool repeating = false)
		{
			const std::wstring file{ path.begin(), path.end() };
			pAudio = std::make_unique<Audio>(file);
			pAudio->SetRepeat(repeating);
		}

		void Play() const {
			pAudio->Play();
			pAudio->Tick();
		}
		
		void SetRepeating(bool repeating) {
			pAudio->SetRepeat(repeating);
			
		}

		void Stop() const {
			pAudio->Stop();
			
		}

		bool IsPlaying()
		{
			return pAudio->IsPlaying();
		}

		std::unique_ptr<Audio> pAudio;

	};

	struct TypeWriter {

		TypeWriter(const std::string& fontPath, Color color, double size):
			color{ color }
		{
			pFont = std::make_unique<Font>(std::wstring{fontPath.begin(), fontPath.end()}, false, false, false, (int)size);
		}

		void DrawString(const std::string& string, double x, double y)
		{
			GAME_ENGINE->SetFont(pFont.get());
			GAME_ENGINE->SetColor(RGB(color.r, color.g, color.b));
			GAME_ENGINE->DrawString(std::wstring{ string.begin(), string.end() }, x, y);
		}

		std::unique_ptr<Font> pFont;
		Color color;

	};

	struct Sprite
	{
		int width{};
		int height{};
		std::unique_ptr<Bitmap> bitmap;
		Sprite(const std::string& texturePath, bool createAlphaChannel, Color AlphaColor)
		{
			const tstring filePath{ texturePath.begin(), texturePath.end() };


			bitmap = std::make_unique<Bitmap>(filePath, createAlphaChannel);
			bitmap->SetTransparencyColor(RGB(AlphaColor.r, AlphaColor.g, AlphaColor.b));	
			width = bitmap->GetWidth();
			height = bitmap->GetHeight();
		}

		void Draw(double left, double top, Rect sourceRect)
		{
			GAME_ENGINE->DrawBitmap(bitmap.get(), left, top, *reinterpret_cast<RECT*>(&sourceRect));//
		}

		void DrawScaled(double left, double top, Rect sourceRect, double scaleX, double scaleY)
		{
			GAME_ENGINE->DrawBitmap(bitmap.get(), left, top, *reinterpret_cast<RECT*>(&sourceRect), scaleX, scaleY);
		}

	};

	sol::state m_State;
	
	sol::table m_GameEngineLuaTable;

	std::vector<sol::function> m_TickEventQueue;
	std::vector<sol::function> m_PaintEventQueue;
	std::vector<sol::function> m_KeyPressedEventQueue;

	void CreateEventBindings();
	void CreateInitializationFunctions();
	void CreateDrawFunctions();
	void CreateMiscFunctions();
	void CreateDebugFunctions();
	void CreateUserTypes();
	
};