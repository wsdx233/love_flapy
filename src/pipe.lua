local constants = require("src.constants")

local Pipe = {}
Pipe.__index = Pipe

function Pipe.new(x, y, h, type)
    return setmetatable({
        x = x,
        y = y,
        w = constants.PIPE_WIDTH,
        h = h,
        passed = false,
        type = type
    }, Pipe)
end

function Pipe:update(dt)
    self.x = self.x - constants.PIPE_SPEED * dt
end

function Pipe:isOffScreen()
    return self.x + self.w < 0
end

function Pipe:draw()
    local r, g, b = unpack(constants.COLORS.PIPE)
    
    -- Main body
    love.graphics.setColor(r, g, b)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h, 4, 4)
    
    -- Side highlight
    love.graphics.setColor(r + 0.1, g + 0.1, b + 0.1)
    love.graphics.rectangle("fill", self.x, self.y, self.w * 0.2, self.h, 2, 2)
    
    -- Pipe Cap
    love.graphics.setColor(r - 0.1, g - 0.1, b - 0.1)
    local capH = 24
    if self.type == "top" then
        love.graphics.rectangle("fill", self.x - 4, self.y + self.h - capH, self.w + 8, capH, 4, 4)
        -- Shine on cap
        love.graphics.setColor(r + 0.2, g + 0.2, b + 0.2)
        love.graphics.rectangle("fill", self.x - 2, self.y + self.h - capH + 2, 6, capH - 4)
    else
        love.graphics.rectangle("fill", self.x - 4, self.y, self.w + 8, capH, 4, 4)
        -- Shine on cap
        love.graphics.setColor(r + 0.2, g + 0.2, b + 0.2)
        love.graphics.rectangle("fill", self.x - 2, self.y + 2, 6, capH - 4)
    end
end

return Pipe
