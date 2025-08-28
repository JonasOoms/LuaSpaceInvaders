-- Init

GameEngine.SetTitle("Space Invaders")
GameEngine.SetFrameRate(50)

-- Globals

function IsRectInRect(rectA, rectB)
    if rectA.right < rectB.left or rectB.right < rectA.left then
        return false
    end

    -- Check if one rectangle is completely above or below the other
    if rectA.bottom < rectB.top or rectB.bottom < rectA.top then
        return false
    end

    -- Rectangles overlap
    return true
end


local Highscore = 0
local score = 0
local lives = 3
local round = 1
local enemies = {}
local enemyBullets = {}
local effects = {}

local gameOver = false
local playerMoveLock = false

-- Resources

local Sprites = Sprite.new("resources/sprites1.bmp", true, Color.new(0,0,0))
local ProjectileSprites = Sprite.new("resources/projectiles1.bmp", true, Color.new(0,0,0))
local BackgroundMusic = AudioFile.new("resources/music.wav", false)
local AlternativeBackgroundMusic = AudioFile.new("resources/musicalternative.wav",false)
local AlternativeBackgroundMusic2 = AudioFile.new("resources/musicalternative2.wav", false)
local shootSound = AudioFile.new("resources/shoot.wav", false)
local invaderDeathSound = AudioFile.new("resources/invaderkilled.wav", false)
local playerDeathSound = AudioFile.new("resources/explosion.wav", false)
local ufoSound = AudioFile.new("resources/ufo.wav", true)
local SpaceInvadersTypeWriter = TypeWriter.new("resources/CosmicAlien.ttf", Color.new(0,255,0), 30);
local SpaceInvadersGameOverTypeWriter = TypeWriter.new("resources/CosmicAlien.ttf", Color.new(0,255,0), 100);

local SelectedMusic = BackgroundMusic

-- Timer Class
local Timers ={}
local Timer = {}

function Timer.new(duration, call)
    local timerObject = {
        duration = duration,
        callback = call,
        elapsed = 0,
        active = true
    }

    return setmetatable(timerObject, {__index = Timer})
end


function Timer:update(dt)
    if not self.active then return end

    self.elapsed = self.elapsed + dt
    if self.elapsed >= self.duration then
        self.active = false
        if self.callback then
            self.callback()
        end
    end
end

function Timer:reset()
    self.elapsed = 0
    self.active = true
end

function Timer:stop()
    self.active = false
end

-- Player Class
local PlayerClass = {}
function PlayerClass.new()
    local player = {
        x = GameEngine.GetScreenWidth()/2,
        y = GameEngine.GetScreenHeight() + 200,
        scale = 5.0,
        speed = 200,
        alternativeSprite = false
    }
    return setmetatable(player, {__index = PlayerClass})
end

function PlayerClass:Update(deltaTime)
    if (not playerMoveLock) then
        if (GameEngine.IsKeyDown('A')) then
            self.x = self.x - deltaTime*self.speed
        end
    
        if (GameEngine.IsKeyDown('D')) then
            self.x = self.x + deltaTime*self.speed
        end
        if (self.x < 0) then
            self.x = 0
        end
        
        if (self.x >= GameEngine.GetScreenWidth() - 13) then
            self.x = GameEngine.GetScreenWidth() -13
        end
    end
end


function PlayerClass:Draw()
    if (not self.alternativeSprite) then
        Sprites:DrawScaled(self.x , self.y, Rect.new(0,0,13,8),self.scale,self.scale)
    else
        Sprites:DrawScaled(self.x , self.y, Rect.new(0, 8,13,8+8),self.scale,self.scale)
    end
    

end

-- enemy class

local EnemyClass = {}
function EnemyClass.new(positionX,positionY, offsetX,offsetY, points)
    local enemy = {
        x = positionX,
        y = positionY,
        scale = 5.0,
        velocity = Vector2.new(0,0),
        spriteOffsetX = offsetX,
        spriteOffsetY = offsetY,
        alternativeSprite = false,
        points = points
    }
    return setmetatable(enemy, {__index = EnemyClass})
end

function EnemyClass:Update(deltaTime)
    --GameEngine.PrintDebugString("X: "..self.velocity.x..", Y: "..self.velocity.y)
    if (self.velocity.x > 1 and self.velocity.y > 1) then
        self.alternativeSprite = not self.alternativeSprite
    end
    self.x = self.x + self.velocity.x 
    self.y = self.y + self.velocity.y 
    self.velocity = Vector2.new(0,0)

end


function EnemyClass:Draw()
    if (self.alternativeSprite) then
        Sprites:DrawScaled(self.x , self.y, Rect.new(self.spriteOffsetX,self.spriteOffsetY+8 ,self.spriteOffsetX+12,self.spriteOffsetY+8+8),self.scale,self.scale)
    else
        Sprites:DrawScaled(self.x , self.y, Rect.new(self.spriteOffsetX,self.spriteOffsetY,self.spriteOffsetX+12,self.spriteOffsetY+8),self.scale,self.scale)
    end
end

--

local ExplosionEffectClass = {}

function ExplosionEffectClass.new(x,y)
    local explosionEffect ={
        x = x,
        y = y,
        scale = 5.0,
        currentTime = 0,
        timeBeforeStop = 0.5,
        deleteFlag = false
    }
    return setmetatable(explosionEffect, {__index = ExplosionEffectClass})
end

function ExplosionEffectClass:Draw()
    Sprites:DrawScaled(self.x , self.y, Rect.new(88,0,88+12,8),self.scale,self.scale)

end

function ExplosionEffectClass:Update(deltaTime)

    self.currentTime = self.currentTime + deltaTime

    if (self.currentTime >= self.timeBeforeStop) then
        GameEngine.PrintDebugString("Destroy!")
        self.deleteFlag = true
    end


end

-- Player Bullet

local PlayerBulletClass = {}

function PlayerBulletClass.new(spawnX,spawnY)
    local PlayerBullet = {
        x = spawnX,
        y = spawnY,
        scale = 5.0,
        speed = 500,
        currentTime = 0,
        timePerFrame = 0.2,
        currentFrame = 0
    }
    return setmetatable(PlayerBullet, {__index = PlayerBulletClass})
end

function PlayerBulletClass:Update(deltaTime)
    self.y = self.y - deltaTime*self.speed

    self.currentTime = self.currentTime + deltaTime

    if (self.currentTime >= self.timePerFrame) then
        self.currentTime = 0
        if (self.currentFrame + 1 == 5) then
            self.currentFrame = 0
        else
            self.currentFrame = self.currentFrame + 1
        end
    end


end

function PlayerBulletClass:Draw()
    local offset = (3*self.currentFrame)
    Sprites:DrawScaled(self.x , self.y, Rect.new(offset,16, offset+3,16+8),self.scale,self.scale)
end

-- enemy bullet

local EnemyBulletClass = {}

function EnemyBulletClass.new(spawnX,spawnY)
    local EnemyBullet = {
        x = spawnX,
        y = spawnY,
        scale = 5.0,
        speed = 300,
        currentTime = 0,
        timePerFrame = 0.2,
        currentFrame = 0
    }
    return setmetatable(EnemyBullet, {__index = EnemyBulletClass})
end

function EnemyBulletClass:Update(deltaTime)
    self.y = self.y + deltaTime*self.speed

    self.currentTime = self.currentTime + deltaTime

    if (self.currentTime >= self.timePerFrame) then
        self.currentTime = 0
        if (self.currentFrame + 1 == 4) then
            self.currentFrame = 0
        else
            self.currentFrame = self.currentFrame + 1
        end
    end


end

function EnemyBulletClass:Draw()
    local offset = (3*self.currentFrame)
    Sprites:DrawScaled(self.x , self.y, Rect.new(offset,24, offset+3,24+8),self.scale,self.scale)
end

-- MoverObject

local MoverObject = {
    movements = 0,
    goingLeft = false,
    currentTime = 0,
    timePerMovement = 2,
}

function MoverObject:Update(deltaTime)
    self.currentTime = self.currentTime + deltaTime
    if (self.currentTime >= self.timePerMovement) then
        self.movements = self.movements + 1
        self.currentTime = 0

        local velocity = Vector2.new(0,0)
        if (self.movements == 5) then
            velocity = Vector2.new(0,50)
            self.goingLeft = not self.goingLeft
            self.movements = 0
            self.timePerMovement = self.timePerMovement *0.9
        else
            if (self.goingLeft) then
                velocity = Vector2.new(-50,0)
            else
                velocity = Vector2.new(50,0)
            end
        end
        
        for i,v in pairs(enemies) do
           v.velocity = velocity
           v.alternativeSprite = not v.alternativeSprite
        end

    end
end

function MoverObject:Reset() 
    self.movements = 0
    self.goingLeft = false
    self.currentTime = 0
    self.timePerMovement = 2
end
-- PlayerShieldClass

local PlayerShieldClass = {}

function PlayerShieldClass.new(x, y, width, height, blockSize, cutoutRadius, topCurveRadius)
    local PlayerShield = {
        collisionBox = Rect.new(x, y, x + width * blockSize, y + height * blockSize),
        shieldBlocks = {}
    }

    -- Center positions for the curves
    local bottomCenterX = x + math.floor(width / 2) * blockSize -- Center of the bottom cutout
    local bottomCenterY = y + height * blockSize                -- Bottom of the shield

    local topLeftCenterX = x                                    -- Top-left corner center
    local topLeftCenterY = y

    local topRightCenterX = x + width * blockSize               -- Top-right corner center
    local topRightCenterY = y

    for row = 1, height do
        for col = 1, width do
            -- Compute the block's center coordinates
            local blockX = x + (col - 1) * blockSize + blockSize / 2
            local blockY = y + (row - 1) * blockSize + blockSize / 2

            -- Determine if the block is within the bottom cutout
            local distanceToBottomCutout = math.sqrt((blockX - bottomCenterX) ^ 2 + (blockY - bottomCenterY) ^ 2)
            local isInBottomCutout = distanceToBottomCutout <= cutoutRadius

            -- Determine if the block is within the top-left corner curve
            local distanceToTopLeftCurve = math.sqrt((blockX - topLeftCenterX) ^ 2 + (blockY - topLeftCenterY) ^ 2)
            local isInTopLeftCurve = distanceToTopLeftCurve <= topCurveRadius

            -- Determine if the block is within the top-right corner curve
            local distanceToTopRightCurve = math.sqrt((blockX - topRightCenterX) ^ 2 + (blockY - topRightCenterY) ^ 2)
            local isInTopRightCurve = distanceToTopRightCurve <= topCurveRadius

            -- Skip blocks that fall within any of the excluded regions
            if not (isInBottomCutout or isInTopLeftCurve or isInTopRightCurve) then
                local block = Rect.new(
                    x + (col - 1) * blockSize,
                    y + (row - 1) * blockSize,
                    x + (col - 1) * blockSize + blockSize,
                    y + (row - 1) * blockSize + blockSize
                )
                table.insert(PlayerShield.shieldBlocks, block)
            end
        end
    end

    return setmetatable(PlayerShield, { __index = PlayerShieldClass })
end

function PlayerShieldClass:Draw()
    GameEngine.SetColor(0,255,0)
    --GameEngine.DrawRect(self.collisionBox.left, self.collisionBox.top, self.collisionBox.right, self.collisionBox.bottom)
    for i,v in pairs(self.shieldBlocks) do
        GameEngine.FillRect(v.left, v.top, v.right, v.bottom)
    end
end

function PlayerShieldClass:CheckCollisionWithBullet(bullet)
    bulletCollisionBox = Rect.new(bullet.x, bullet.y, bullet.x + 3, bullet.y + 13)

    local blocksToRemove = {}

    if (IsRectInRect(self.collisionBox, bulletCollisionBox)) then
        for index, block in pairs(self.shieldBlocks) do
            if (IsRectInRect(block, bulletCollisionBox)) then
                table.insert(blocksToRemove, index)
            end
        end
    end

    for i,v in pairs(blocksToRemove) do
        table.remove(self.shieldBlocks, v)
    end
    
    if (#blocksToRemove > 0) then
        return true
    end
    
    return false
end
-- UFO class

local UFOClass = {}

function UFOClass.new()
    local UFOObject = {
        x = GameEngine.GetScreenWidth(),
        y = 40,
        scale = 5.0,
        speed = 200
    }
    return setmetatable(UFOObject, {__index = UFOClass})
end

function UFOClass:Update(deltaTime)
    self.x = self.x - self.speed*deltaTime
    ufoSound:play()
end

function UFOClass:Draw()
    Sprites:DrawScaled(self.x , self.y, Rect.new(51,0,51+13,8),self.scale,self.scale)
end

--
local player = PlayerClass.new()
local playerBullet
local shield1 = PlayerShieldClass.new(100, 550, 30, 20, 5, 40,10)
local shield2 = PlayerShieldClass.new(450, 550, 30, 20, 5, 40,10)
local shield3 = PlayerShieldClass.new(800, 550, 30, 20, 5, 40,10)
local ufo
--

-- functions

local function SpawnEnemies(enemyTable)
    -- squids 1st row
 
    for columnIndex = 1,10 do
        table.insert(enemyTable, EnemyClass.new( 70*columnIndex, 250, 38, 0, 10))
    end
    for columnIndex = 1,10 do
        table.insert(enemyTable, EnemyClass.new(70*columnIndex, 50, 26, 0, 30))
    end

    for columnIndex = 1,10 do
        table.insert(enemyTable, EnemyClass.new( 70*columnIndex, 100, 13, 0, 20))
    end

    for columnIndex = 1,10 do
        table.insert(enemyTable, EnemyClass.new( 70*columnIndex, 150, 13, 0, 20))
    end

    for columnIndex = 1,10 do
        table.insert(enemyTable, EnemyClass.new( 70*columnIndex, 200, 38, 0, 10))
    end
    GameEngine.PrintDebugString("Spawned all enemies!")
end

local function CollideWithEnemy(enemy, positionX, positionY) 
    collision = Rect.new(enemy.x,enemy.y, enemy.x+(13*enemy.scale), enemy.y+(8*enemy.scale))
    return positionX >= collision.left and positionX <= collision.right and positionY >= collision.top and positionY <= collision.bottom
end

local function NewRound() 
    score = score + 500
    round = round + 1 

    MoverObject:Reset()
    SpawnEnemies(enemies)


    
end

local function NewGame()
    player.alternativeSprite = false
    playerBullet = nil
    Timers = {}
    enemies = {}
    enemyBullets = {}
    effects = {}

    shield1 = PlayerShieldClass.new(100, 550, 30, 20, 5, 40,10)
    shield2 = PlayerShieldClass.new(450, 550, 30, 20, 5, 40,10)
    shield3 = PlayerShieldClass.new(800, 550, 30, 20, 5, 40,10)
    
    SpawnEnemies(enemies)

    if (Highscore < score) then
        Highscore = score
    end
    score = 0
    lives = 3

    MoverObject:Reset()

    playerMoveLock = false

    gameOver = false



end

local function GameOver()
    gameOver = true

end

local function PlayerDeath()
    playerDeathSound:play()
    playerMoveLock = true
    player.alternativeSprite = true
    -- play death sound
    if (lives-1 ~= 0) then
        lives = lives - 1
        table.insert(Timers, Timer.new(3, function()
            playerMoveLock = false
            player.alternativeSprite = false
            enemyBullets = {}
        end)
        )
    else
        lives = 0
        GameOver()
    end

end

local function DrawLives()
    SpaceInvadersTypeWriter:DrawString("LIVES<"..lives..">", 20, GameEngine.GetScreenHeight() -40)
    for i = 1,lives-1 do
        Sprites:DrawScaled(100+50*i , GameEngine.GetScreenHeight() - 40, Rect.new(0,0,13,8),3,3)
    end
end

local function SpawnUFO()
    ufo = UFOClass.new()
end

local function KillUFO()
    ufo = nil
    table.insert(Timers, Timer.new(16, SpawnUFO))
end

local function ManualLoop()
   SelectedMusic:play()
  
end

SpawnEnemies(enemies)

KillUFO()

GameEngine.PaintEventConnect(function()
    GameEngine.FillWindowRect(Color.new(0,0,0))
    if (not gameOver) then
        player:Draw()
    SpaceInvadersTypeWriter:DrawString("SCORE<"..score..">", 30,0)
    SpaceInvadersTypeWriter:DrawString("HI-SCORE<"..Highscore..">", GameEngine.GetScreenWidth() - 250,0)
    
    if (playerBullet) then
        playerBullet:Draw()
        --GameEngine.DrawRect(playerBullet.x, playerBullet.y, playerBullet.x +10, playerBullet.y +10)
    end

    for i,v in pairs(enemies) do
        v:Draw()
        --GameEngine.DrawRect(v.x,v.y, v.x+(13*v.scale), v.y+(8*v.scale))
    end

    if (ufo) then
        ufo:Draw()
    end

    for i, v in pairs(enemyBullets) do
        v:Draw()
    end


    for i,v in pairs(effects) do
        v:Draw()
    end

    shield1:Draw()
    shield2:Draw()
    shield3:Draw()

    DrawLives()
else
    SpaceInvadersGameOverTypeWriter:DrawString("GAME OVER", GameEngine.GetScreenWidth()/2 - 250, GameEngine.GetScreenHeight()/2 - 100)
    if (Highscore < score) then
        SpaceInvadersTypeWriter:DrawString("NEW HIGH SCORE: "..score, GameEngine.GetScreenWidth()/2 - 120, GameEngine.GetScreenHeight()/2 + 30)
    else
        SpaceInvadersTypeWriter:DrawString("SCORE: "..score, GameEngine.GetScreenWidth()/2 - 30, GameEngine.GetScreenHeight()/2 + 30)
    end
    SpaceInvadersTypeWriter:DrawString("PRESS F TO CONTINUE", GameEngine.GetScreenWidth()/2 - 130, GameEngine.GetScreenHeight()/2 + 60)
end
    GameEngine.SetColor(255,255,255)
    --GameEngine.DrawRect(player.x,player.y, player.x+(13*player.scale), player.y+(8*player.scale))
end)

GameEngine.TickEventConnect(function(deltaTime)
    ManualLoop()
    if (not gameOver) then
        player:Update(deltaTime)
    if (GameEngine.IsKeyDown('F')) then
        if (not playerMoveLock) then
            if (playerBullet == nil) then
                playerBullet = PlayerBulletClass.new(player.x +(13*player.scale)/2, player.y)
                shootSound:play()
            end
        end
    end


    if (ufo) then
        ufo:Update(deltaTime)
        if (ufo.x < 0) then
            KillUFO()
        end
    end

    if (playerBullet) then
        playerBullet:Update(deltaTime)

        
        if playerBullet.x < 0 or playerBullet.x > GameEngine.GetScreenWidth() or playerBullet.y < 0 or playerBullet.y > GameEngine.GetScreenHeight() then
            playerBullet = nil
        end
        
        if (ufo) then
            if (playerBullet) then
                if (CollideWithEnemy(ufo, playerBullet.x, playerBullet.y)) then
                    table.insert(effects, ExplosionEffectClass.new(ufo.x, ufo.y))
                    KillUFO()
                    playerBullet = nil
                    invaderDeathSound:play()
                    score = 300 + score
                end
            end
        end

    end

    MoverObject:Update(deltaTime)

    for i, v in pairs(enemies) do
        v:Update()

        if (v.y > GameEngine.GetScreenHeight() - 150) then
            GameOver()
        end

        -- random 1/50 to shoot a bullet per frame
        local randomChance = math.random(1,500)
        if (randomChance < 2) then
            table.insert(enemyBullets, EnemyBulletClass.new(v.x, v.y))
        end

        if (playerBullet) then

            
            local value = CollideWithEnemy(v, playerBullet.x, playerBullet.y)
            if (value) then
                table.insert(effects, ExplosionEffectClass.new(v.x, v.y))
                table.remove(enemies, i)
                playerBullet = nil
                invaderDeathSound:play()
                score = v.points + score
            end
            
            if (playerBullet) then
                if (shield1:CheckCollisionWithBullet(playerBullet)) then
                    playerBullet = nil
                end
            end
            if (playerBullet) then
                if (shield2:CheckCollisionWithBullet(playerBullet)) then
                    playerBullet = nil
                end
            end
            if (playerBullet) then
                if (shield3:CheckCollisionWithBullet(playerBullet)) then
                    playerBullet = nil
                end
            end
            

        end
    end

    for i, v in pairs(enemyBullets) do
        v:Update(deltaTime)
        if (shield1:CheckCollisionWithBullet(v)) then
            table.remove(enemyBullets, i)
            break;
        end
        if (shield2:CheckCollisionWithBullet(v)) then
            table.remove(enemyBullets, i)
            break;
        end
        if (shield3:CheckCollisionWithBullet(v)) then
            table.remove(enemyBullets, i)
            break;
        end
        if (CollideWithEnemy(player, v.x, v.y)) then
            if (not playerMoveLock) then
                PlayerDeath()
            end
        end
    end

    for i,v in pairs(effects) do
        v:Update(deltaTime)
        if (v.deleteFlag) then
            table.remove(effects, i)
        end
    end

    if (#enemies == 0) then 
        NewRound()
    end
else
    if (GameEngine.IsKeyDown('F')) then
        NewGame()
    end

end

end)

GameEngine.TickEventConnect(function(deltaTime)
    for index, timer in pairs(Timers) do
        timer:update(deltaTime)
        if (timer.active ~= true) then
            table.remove(Timers, index)
        end

    end
end)

