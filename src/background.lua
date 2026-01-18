local constants = require("src.constants")

local Background = {}
Background.__index = Background

function Background.new()
    local self = setmetatable({}, Background)
    
    -- Two layers of parallax background
    self.layers = {
        {
            x = 0,
            speed = constants.PIPE_SPEED * 0.2,
            color = constants.COLORS.BG_FAR,
            height = constants.WINDOW_HEIGHT * 0.8,
            y_offset = constants.WINDOW_HEIGHT * 0.2,
            objects = {},
            total_width = 0
        },
        {
            x = 0,
            speed = constants.PIPE_SPEED * 0.5,
            color = constants.COLORS.BG_NEAR,
            height = constants.WINDOW_HEIGHT * 0.6,
            y_offset = constants.WINDOW_HEIGHT * 0.4,
            objects = {},
            total_width = 0
        }
    }
    
    -- Initialize shapes to fill more than screen width
    for i, layer in ipairs(self.layers) do
        local current_x = 0
        -- Fill up to at least 2x screen width to ensure no gaps
        while current_x < constants.WINDOW_WIDTH * 2 do
            local width = love.math.random(100, 200)
            local height = love.math.random(layer.height * 0.5, layer.height)
            local color = layer.color
            -- slightly vary color for visual interest
            color = color and {
                color[1] * love.math.random(80, 120) / 100,
                color[2] * love.math.random(80, 120) / 100,
                color[3] * love.math.random(80, 120) / 100,
                1
            }
            table.insert(layer.objects, {
                x = current_x,
                width = width,
                height = height,
                color = color
            })
            current_x = current_x + width
        end
        layer.total_width = current_x
    end
    
    return self
end

function Background:update(dt)
    for _, layer in ipairs(self.layers) do
        layer.x = layer.x - layer.speed * dt
        
        -- Wrap the entire layer position when it moves one full total_width
        if layer.x <= -layer.total_width then
            layer.x = layer.x + layer.total_width
        end
    end
end

function Background:reset()
    for _, layer in ipairs(self.layers) do
        layer.x = 0
    end
end

function Background:draw()
    for _, layer in ipairs(self.layers) do
        -- Draw the layer twice for seamless wrapping
        for i = 0, 1 do
            local offset_x = layer.x + (i * layer.total_width)
            for _, obj in ipairs(layer.objects) do
                
                love.graphics.setColor(obj.color)
                love.graphics.rectangle("fill", offset_x + obj.x, layer.y_offset + (layer.height - obj.height), obj.width, obj.height)
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return Background
