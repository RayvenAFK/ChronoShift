local Config = require("config.settings")
local Input = require("core.input")
local Screen = require("core.screen")
local Sfx = require("core.sfx")
local Buttons = require("ui.buttons")

local Menu = {}
Menu.__index = Menu

local SLIDER_STEP = 0.1

function Menu.new(items, layout)
    layout = layout or {}

    local w = layout.w or 280
    local h = layout.h or 44
    local gap = layout.gap or 10
    local x = layout.x or (Screen.w - w) / 2
    local y = layout.y or 250

    for i, item in ipairs(items) do
        Buttons.new(item)
        item.x = x
        item.y = y + (i - 1) * (h + gap)
        item.w = w
        item.h = h
    end

    return setmetatable({ items = items, index = 1 }, Menu)
end

function Menu:focus(index)
    if index ~= self.index then
        self.index = index
        Sfx.play("hover")
    end
end

function Menu:activate(item)
    if item.locked then
        Sfx.play("deny")
        return
    end

    Sfx.play("click")

    if item.kind == "toggle" then
        item.set(not item.get())
    elseif item.onClick then
        item.onClick()
    end
end

function Menu:update(dt)
    local mouseX, mouseY = Screen.mouse()

    if self.lastX and (mouseX ~= self.lastX or mouseY ~= self.lastY) then
        for i, item in ipairs(self.items) do
            if Buttons.contains(item, mouseX, mouseY) then
                self:focus(i)
            end
        end
    end

    self.lastX, self.lastY = mouseX, mouseY

    if self.dragging then
        Buttons.setSliderFromMouse(self.dragging, mouseX)
    end

    for i, item in ipairs(self.items) do
        Buttons.update(item, dt, i == self.index)
    end
end

function Menu:draw()
    for i, item in ipairs(self.items) do
        Buttons.draw(item, i == self.index)
    end
end

function Menu:keypressed(key)
    local item = self.items[self.index]

    if Input.matches("up", key) then
        self:focus((self.index - 2) % #self.items + 1)
        return true
    elseif Input.matches("down", key) then
        self:focus(self.index % #self.items + 1)
        return true
    elseif Input.matches("menuLeft", key) or Input.matches("menuRight", key) then
        local step = Input.matches("menuRight", key) and SLIDER_STEP or -SLIDER_STEP

        if item.kind == "slider" then
            item.set(math.max(0, math.min(1, item.get() + step)))
            Sfx.play("hover")
        elseif item.kind == "toggle" then
            self:activate(item)
        end

        return true
    elseif Input.matches("confirm", key) then
        self:activate(item)
        return true
    end

    return false
end

function Menu:mousepressed(x, y, button)
    if button ~= 1 then
        return false
    end

    for i, item in ipairs(self.items) do
        if Buttons.contains(item, x, y) then
            self.index = i

            if item.kind == "slider" then
                if Buttons.hitSlider(item, x, y) then
                    self.dragging = item
                    Buttons.setSliderFromMouse(item, x)
                end
            else
                self:activate(item)
            end

            return true
        end
    end

    return false
end

function Menu:mousereleased()
    if self.dragging then
        self.dragging = nil
        Sfx.play("hover")
    end
end

return Menu
