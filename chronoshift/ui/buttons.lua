local Config = require("config.settings")
local Assets = require("core.assets")

local Buttons = {}

local C = Config.ui.colors

local function setColor(color, alpha)
    love.graphics.setColor(color[1], color[2], color[3], alpha or color[4] or 1)
end

local function mix(a, b, t)
    return {
        a[1] + (b[1] - a[1]) * t,
        a[2] + (b[2] - a[2]) * t,
        a[3] + (b[3] - a[3]) * t,
        (a[4] or 1) + ((b[4] or 1) - (a[4] or 1)) * t,
    }
end

Buttons.setColor = setColor

function Buttons.panel(x, y, w, h, fill, border, radius)
    setColor(fill)
    love.graphics.rectangle("fill", x, y, w, h, radius or 8, radius or 8)

    if border then
        setColor(border)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", x, y, w, h, radius or 8, radius or 8)
        love.graphics.setLineWidth(1)
    end
end

function Buttons.new(def)
    def.kind = def.kind or "button"
    def.hover = 0
    def.x = def.x or 0
    def.y = def.y or 0
    def.w = def.w or 280
    def.h = def.h or 44

    return def
end

function Buttons.contains(button, x, y)
    return x >= button.x and x <= button.x + button.w and y >= button.y and y <= button.y + button.h
end

function Buttons.update(button, dt, focused)
    local target = focused and 1 or 0
    local speed = 10 * dt

    if button.hover < target then
        button.hover = math.min(target, button.hover + speed)
    else
        button.hover = math.max(target, button.hover - speed)
    end
end

local function sliderTrack(button)
    local width = 150
    return button.x + button.w - width - 18, button.y + button.h / 2, width
end

function Buttons.setSliderFromMouse(button, mouseX)
    local x, _, width = sliderTrack(button)
    local value = math.max(0, math.min(1, (mouseX - x) / width))

    button.set(value)
end

function Buttons.hitSlider(button, mouseX, mouseY)
    local x, y, width = sliderTrack(button)

    return mouseX >= x - 10 and mouseX <= x + width + 10 and mouseY >= y - 14 and mouseY <= y + 14
end

function Buttons.draw(button, focused)
    local locked = button.locked
    local fill = mix(C.panel, C.panelHover, button.hover)
    local border = mix({ C.border[1], C.border[2], C.border[3], 0.35 }, { C.accent[1], C.accent[2], C.accent[3], 1 }, button.hover)

    if locked then
        fill = C.panelLocked
        border = { 0.3, 0.3, 0.4, 0.5 }
    end

    local lift = button.hover * 2

    Buttons.panel(button.x, button.y - lift, button.w, button.h, fill, border)

    local font = Assets.font(button.fontSize or 20)

    love.graphics.setFont(font)

    local textY = button.y - lift + (button.h - font:getHeight()) / 2

    setColor(locked and C.textDim or C.text, locked and 0.6 or 1)

    if button.kind == "button" then
        love.graphics.printf(button.label, button.x, textY, button.w, "center")
    else
        love.graphics.print(button.label, button.x + 18, textY)
    end

    if button.kind == "toggle" then
        local on = button.get()

        setColor(on and C.good or C.textDim)
        love.graphics.printf(on and "ON" or "OFF", button.x, textY, button.w - 18, "right")
    elseif button.kind == "slider" then
        local x, y, width = sliderTrack(button)
        local value = button.get()

        setColor({ 0.2, 0.25, 0.4 })
        love.graphics.rectangle("fill", x, y - 3, width, 6, 3, 3)
        setColor(C.accent)
        love.graphics.rectangle("fill", x, y - 3, width * value, 6, 3, 3)
        setColor({ 1, 1, 1 })
        love.graphics.circle("fill", x + width * value, y, 8)
    end

    if focused and not locked then
        setColor(C.accent, 0.9)
        love.graphics.polygon("fill", button.x - 14, button.y + button.h / 2 - 6, button.x - 14, button.y + button.h / 2 + 6, button.x - 5, button.y + button.h / 2)
    end
end

return Buttons
