local constants = require("src.constants")
local Bird = require("src.bird")
local Pipe = require("src.pipe")
local Background = require("src.background")

local bird
local background
local pipes = {}
local pipe_timer = 0
local score = 0
local game_over = false
local started = false
local shake_time = 0
local bg_shader

local shader_code = [[
    extern vec3 top_color;
    extern vec3 bot_color;
    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
        float p = screen_coords.y / 600.0;
        return vec4(mix(top_color, bot_color, p), 1.0);
    }
]]

function love.load()
    love.window.setTitle("Flappy Block Deluxe")
    love.window.setMode(constants.WINDOW_WIDTH, constants.WINDOW_HEIGHT)
    
    local fontPath = "assets/font.ttf"
    if love.filesystem.getInfo(fontPath) then
        local customFont = love.graphics.newFont(fontPath, 24)
        love.graphics.setFont(customFont)
    end

    bg_shader = love.graphics.newShader(shader_code)
    bg_shader:send("top_color", constants.COLORS.SKY_TOP)
    bg_shader:send("bot_color", constants.COLORS.SKY_BOT)
    
    bird = Bird.new()
    background = Background.new()
end

function spawnPipe()
    local min_height = 60
    local max_height = constants.WINDOW_HEIGHT - constants.PIPE_GAP - min_height
    local height = love.math.random(min_height, max_height)
    
    table.insert(pipes, Pipe.new(constants.WINDOW_WIDTH, 0, height, "top"))
    table.insert(pipes, Pipe.new(constants.WINDOW_WIDTH, height + constants.PIPE_GAP, constants.WINDOW_HEIGHT - height - constants.PIPE_GAP, "bottom"))
end

function resetGame()
    bird:reset()
    background:reset()
    pipes = {}
    pipe_timer = 0
    score = 0
    game_over = false
    started = true
    shake_time = 0
end

function love.keypressed(key)
    if key == "space" or key == "up" then
        if not started then
            started = true
        elseif game_over then
            resetGame()
        else
            bird:jump()
        end
    end
end

function love.update(dt)
    if shake_time > 0 then
        shake_time = shake_time - dt
    end

    if not started or game_over then return end
    
    background:update(dt)
    bird:update(dt)
    
    pipe_timer = pipe_timer + dt
    if pipe_timer > constants.PIPE_SPAWN_TIME then
        spawnPipe()
        pipe_timer = 0
    end
    
    for i = #pipes, 1, -1 do
        local p = pipes[i]
        p:update(dt)
        
        if bird:collides(p) then
            game_over = true
            shake_time = 0.3
        end
        
        if not p.passed and p.type == "top" and bird.x > p.x + p.w then
            p.passed = true
            score = score + 1
        end
        
        if p:isOffScreen() then
            table.remove(pipes, i)
        end
    end
    
    if bird:isOutOfBounds() then
        game_over = true
        shake_time = 0.3
    end
end

function love.draw()
    -- 1. Draw Background with Shader
    love.graphics.setShader(bg_shader)
    love.graphics.rectangle("fill", 0, 0, constants.WINDOW_WIDTH, constants.WINDOW_HEIGHT)
    love.graphics.setShader()
    
    background:draw()
    
    -- 2. Apply Screen Shake
    love.graphics.push()
    if shake_time > 0 then
        local dx = love.math.random(-6, 6)
        local dy = love.math.random(-6, 6)
        love.graphics.translate(dx, dy)
    end
    
    for _, p in ipairs(pipes) do
        p:draw()
    end
    
    bird:draw()
    love.graphics.pop()
    
    -- 3. UI
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("SCORE: " .. score, 0, 40, constants.WINDOW_WIDTH, "center")
    
    if not started then
        love.graphics.setColor(0, 0, 0, 0.3)
        love.graphics.rectangle("fill", 0, 0, constants.WINDOW_WIDTH, constants.WINDOW_HEIGHT)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("FLAPPY BLOCK DELUXE", 0, constants.WINDOW_HEIGHT / 2 - 60, constants.WINDOW_WIDTH, "center")
        love.graphics.printf("Press SPACE to Start", 0, constants.WINDOW_HEIGHT / 2, constants.WINDOW_WIDTH, "center")
    elseif game_over then
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", 0, 0, constants.WINDOW_WIDTH, constants.WINDOW_HEIGHT)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("GAME OVER", 0, constants.WINDOW_HEIGHT / 2 - 40, constants.WINDOW_WIDTH, "center")
        love.graphics.printf("Final Score: " .. score, 0, constants.WINDOW_HEIGHT / 2, constants.WINDOW_WIDTH, "center")
        love.graphics.printf("Press SPACE to Restart", 0, constants.WINDOW_HEIGHT / 2 + 40, constants.WINDOW_WIDTH, "center")
    end
end
