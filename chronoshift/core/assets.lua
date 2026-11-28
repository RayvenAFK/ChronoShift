local Config = require("config.settings")

local Assets = {
    images = {},
    fonts = {},
}

function Assets.image(path)
    if Assets.images[path] == nil then
        if love.filesystem.getInfo(path) then
            local image = love.graphics.newImage(path)
            image:setFilter("nearest", "nearest")
            Assets.images[path] = image
        else
            Assets.images[path] = false
        end
    end

    return Assets.images[path] or nil
end

function Assets.font(size)
    if not Assets.fonts[size] then
        local path = Config.ui.fontPath
        local font

        if path and love.filesystem.getInfo(path) then
            font = love.graphics.newFont(path, size)
        else
            font = love.graphics.newFont(size)
        end

        font:setFilter("linear", "linear")
        Assets.fonts[size] = font
    end

    return Assets.fonts[size]
end

return Assets
