local Config = require("config.settings")
local Screen = require("core.screen")

local unpack = table.unpack or unpack

local Manager = {
    screens = {},
    stack = {},
    pending = nil,
    fade = 0,
    fadeDirection = 0,
}

local function top()
    return Manager.stack[#Manager.stack]
end

local function call(screen, method, ...)
    if screen and screen[method] then
        return screen[method](screen, ...)
    end
end

function Manager.register(name, screen)
    Manager.screens[name] = screen
end

function Manager.start(name, ...)
    Manager.stack = {}
    Manager.pending = nil
    Manager.fade = 1
    Manager.fadeDirection = -1
    Manager.enter(name, ...)
end

function Manager.enter(name, ...)
    local screen = Manager.screens[name]

    if not screen then
        error("Unknown screen: " .. tostring(name))
    end

    for _, old in ipairs(Manager.stack) do
        call(old, "leave")
    end

    Manager.stack = { screen }
    call(screen, "enter", ...)
end

function Manager.switch(name, ...)
    if Manager.pending then
        return
    end

    Manager.pending = { name = name, args = { ... } }
    Manager.fadeDirection = 1
end

function Manager.push(name, ...)
    local screen = Manager.screens[name]

    table.insert(Manager.stack, screen)
    call(screen, "enter", ...)
end

function Manager.pop()
    if #Manager.stack > 1 then
        call(top(), "leave")
        table.remove(Manager.stack)
        call(top(), "resume")
    end
end

function Manager.depth()
    return #Manager.stack
end

function Manager.update(dt)
    local speed = dt / Config.ui.fadeTime

    if Manager.fadeDirection ~= 0 then
        Manager.fade = Manager.fade + Manager.fadeDirection * speed

        if Manager.fadeDirection > 0 and Manager.fade >= 1 then
            Manager.fade = 1
            Manager.fadeDirection = -1

            if Manager.pending then
                local pending = Manager.pending
                Manager.pending = nil
                Manager.enter(pending.name, unpack(pending.args))
            end
        elseif Manager.fadeDirection < 0 and Manager.fade <= 0 then
            Manager.fade = 0
            Manager.fadeDirection = 0
        end
    end

    if not Manager.pending then
        call(top(), "update", dt)
    end
end

function Manager.draw()
    love.graphics.setColor(1, 1, 1, 1)

    for _, screen in ipairs(Manager.stack) do
        call(screen, "draw")
    end

    if Manager.fade > 0 then
        love.graphics.setColor(0, 0, 0, Manager.fade)
        love.graphics.rectangle("fill", 0, 0, Screen.w, Screen.h)
    end
end

function Manager.input(method, ...)
    if not Manager.pending then
        return call(top(), method, ...)
    end
end

return Manager
