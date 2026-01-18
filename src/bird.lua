local constants = require("src.constants")

local Bird = {}
Bird.__index = Bird

function Bird.new()
    -- Initialize particle system for smoke trail
    local img = love.graphics.newCanvas(4, 4)
    love.graphics.setCanvas(img)
    love.graphics.clear(1, 1, 1, 0.8)
    love.graphics.setCanvas()
    
    local ps = love.graphics.newParticleSystem(img, 100)
    ps:setParticleLifetime(0.5, 1)
    ps:setEmissionRate(20)
    ps:setSizeVariation(1)
    ps:setLinearAcceleration(-200, -100, -500, 100)
    ps:setColors(1, 1, 1, 0.5, 1, 1, 1, 0)
    ps:setEmissionArea("uniform", constants.BIRD_WIDTH / 4, constants.BIRD_HEIGHT/ 2)

    return setmetatable({
        x = constants.BIRD_X,
        y = constants.BIRD_START_Y,
        w = constants.BIRD_WIDTH,
        h = constants.BIRD_HEIGHT,
        speed = 0,
        rotation = 0,
        ps = ps,
        scaleY = 1,
        scaleX = 1,
        wingTimer = 0
    }, Bird)
end

function Bird:jump()
    self.speed = constants.JUMP_FORCE
    self.scaleY = 0.8 
    self.scaleX = 1.2
end

function Bird:update(dt)
    self.speed = self.speed + constants.GRAVITY * dt
    self.y = self.y + self.speed * dt
    
    -- Smooth rotation logic
    local targetRot = math.atan2(self.speed, constants.PIPE_SPEED * 1.5)
    self.rotation = self.rotation + (targetRot - self.rotation) * dt * 10
    
    -- Recover scale
    self.scaleX = self.scaleX + (1 - self.scaleX) * dt * 10
    self.scaleY = self.scaleY + (1 - self.scaleY) * dt * 10
    
    -- Wing animation
    self.wingTimer = self.wingTimer + dt * 15
    
    -- Update particles
    self.ps:setPosition(self.x, self.y + self.h/2)
    self.ps:update(dt)
end

function Bird:collides(pipe)
    return self.x < pipe.x + pipe.w and
           self.x + self.w > pipe.x and
           self.y < pipe.y + pipe.h and
           self.y + self.h > pipe.y
end

function Bird:isOutOfBounds()
    return self.y < 0 or self.y + self.h > constants.WINDOW_HEIGHT
end

function Bird:draw()
    -- Draw particle trail
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(self.ps)
    
    love.graphics.push()
    love.graphics.translate(self.x + self.w / 2, self.y + self.h / 2)
    love.graphics.rotate(self.rotation)
    love.graphics.scale(self.scaleX, self.scaleY)
    
    -- Back Wing
    local backWingY = math.sin(self.wingTimer + math.pi / 3) * (self.h / 3)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", -self.w / 2 + 4, backWingY - 6, self.w / 2, self.h / 2, 4, 4)
    
    -- Body
    love.graphics.setColor(constants.COLORS.BIRD)
    love.graphics.rectangle("fill", -self.w / 2, -self.h / 2, self.w, self.h, 6, 6)
    
    -- Front Wing
    local frontWingY = math.sin(self.wingTimer) * (self.h / 3)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", -self.w / 2 - 2, frontWingY - 2, self.w / 2, self.h / 2, 4, 4)
    
    -- Eye
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", self.w/4, -self.h/4, 4)
    love.graphics.setColor(0, 0, 0)
    love.graphics.circle("fill", self.w/4 + 1, -self.h/4, 2)
    
    love.graphics.pop()
end

function Bird:reset()
    self.y = constants.BIRD_START_Y
    self.speed = 0
    self.rotation = 0
    self.ps:reset()
end

return Bird
