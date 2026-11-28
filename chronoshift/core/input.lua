local Config = require("config.settings")

local Input = {}

function Input.isDown(action)
    for _, key in ipairs(Config.keys[action]) do
        if love.keyboard.isDown(key) then
            return true
        end
    end

    return false
end

function Input.matches(action, key)
    for _, bound in ipairs(Config.keys[action]) do
        if bound == key then
            return true
        end
    end

    return false
end

function Input.axis()
    local direction = 0

    if Input.isDown("left") then
        direction = direction - 1
    end

    if Input.isDown("right") then
        direction = direction + 1
    end

    return direction
end

return Input
