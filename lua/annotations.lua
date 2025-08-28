
function run_coroutine(func) end

--- @class Color

Color = {
	r = 0,
	g = 0,
	b = 0
}

--- @param r number
--- @param g number
--- @param b number

function Color.new(r,g,b) end

--- @class Rect

    Rect = {
        left = 0,
        top = 0,
        right = 0,
        bottom = 0
    }
    
    --- @param left number
    --- @param top number
    --- @param right number
    --- @param bottom number
    
    function Rect.new(left,top,right, bottom) end

--- @class Vector2

    Vector2 = {
        x = 0,
        y = 0
    }

    --- @param x number
    --- @param y number
    function Vector2.new(x,y) end

--- @class Sprite

Sprite = {
    width = -1,
    height = -1
}


--- @param texturePath string
--- @param createAlphaChannel boolean
--- @param AlphaColor Color
function Sprite.new(texturePath, createAlphaChannel, AlphaColor) end

--- @param left number
--- @param top number
--- @param sourceRect Rect
function Sprite.Draw(left, top, sourceRect) end

function Sprite.DrawScaled(left,top,sourceRect,scaleX,scaleY) end


--- @class AudioFile

    AudioFile = {}

--- @param path string
--- @param repeating boolean
function AudioFile.new(path, repeating) end

function AudioFile.play() end

function AudioFile.stop() end

--- @param repeating boolean
function AudioFile.SetRepeating(repeating) end

--- @return boolean
function AudioFile.IsPlaying() end

--- @class TypeWriter
TypeWriter = {}

--- @param fontPath string
---@param color Color
---@param size number
function TypeWriter.new(fontPath, color, size) end

--- @param string string
--- @param x number
--- @param y number
function TypeWriter:DrawString(string, x, y) end

--- @enum Keys
Keys =
{
    ["SPACE"] = 0,
    ["ESCAPE"] = 1
}

--- @class GameEngine

GameEngine = {}

--- @param tickEventFunction function
function GameEngine.TickEventConnect(tickEventFunction) end

--- @param paintEventFunction function
function GameEngine.PaintEventConnect(paintEventFunction) end

--- @param keyPressedEventFunction function
function GameEngine.KeyPressedEventConnect(keyPressedEventFunction) end

-- @param r number
-- @param g number
-- @param b number
function GameEngine.SetColor(r,g,b) end

--- @param color Color
function GameEngine.FillWindowRect(color) end

--- @param left number
--- @param top number
--- @param right number
--- @param bottom number
function GameEngine.DrawRect(left, top, right, bottom) end

--- @param x1 number
--- @param y1 number
--- @param x2 number
--- @param y2 number
function GameEngine.DrawLine(x1, y1, x2, y2) end

        --- @param left number
        --- @param top number
        --- @param right number
        --- @param bottom number
function GameEngine.DrawOval(left, top, right, bottom) end
        
        --- @param left number
        --- @param top number
        --- @param right number
        --- @param bottom number
        --- @param startdegree number
        --- @param angle number
function GameEngine.DrawArc(left, top, right, bottom, startdegree, angle) end
        
        --- @param left number
        --- @param top number
        --- @param right number
        --- @param bottom number
        --- @param radius number
function GameEngine.DrawRoundRect(left, top, right, bottom, radius) end

--- @param left number
--- @param top number
--- @param right number
--- @param bottom number
function GameEngine.FillRect(left, top, right, bottom) end

--- @param debugString string
function GameEngine.PrintDebugString(debugString) end

--- @param key character
--- @return boolean
function GameEngine.IsKeyDown(key) end

--- @return number
function GameEngine.GetScreenWidth() end

--- @return number
function GameEngine.GetScreenHeight() end

---@param width number
function GameEngine.SetWindowWidth(width) end

---@param height number
function GameEngine.SetWindowHeight(height) end

--- @param framerate number
function GameEngine.SetFrameRate(framerate) end

--- @param name string
function GameEngine.SetTitle(name) end