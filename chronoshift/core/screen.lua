local Config = require("config.settings")

local Screen = {
    w = Config.screen.width,
    h = Config.screen.height,
    scale = 1,
    ox = 0,
    oy = 0,
}

function Screen.resize(windowW, windowH)
    Screen.scale = math.min(windowW / Screen.w, windowH / Screen.h)
    Screen.ox = math.floor((windowW - Screen.w * Screen.scale) / 2)
    Screen.oy = math.floor((windowH - Screen.h * Screen.scale) / 2)
end

function Screen.begin()
    love.graphics.setScissor()
    love.graphics.clear(0, 0, 0, 1)
    love.graphics.push()
    love.graphics.translate(Screen.ox, Screen.oy)
    love.graphics.scale(Screen.scale)
    love.graphics.setScissor(
        Screen.ox,
        Screen.oy,
        math.ceil(Screen.w * Screen.scale),
        math.ceil(Screen.h * Screen.scale)
    )
end

function Screen.finish()
    love.graphics.setScissor()
    love.graphics.pop()
end

function Screen.toVirtual(x, y)
    return (x - Screen.ox) / Screen.scale, (y - Screen.oy) / Screen.scale
end

function Screen.mouse()
    local x, y = love.mouse.getPosition()
    return Screen.toVirtual(x, y)
end

function Screen.setFullscreen(enabled)
    love.window.setFullscreen(enabled, "desktop")
    Screen.resize(love.graphics.getDimensions())
end

return Screen
