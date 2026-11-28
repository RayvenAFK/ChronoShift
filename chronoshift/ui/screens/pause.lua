local Config = require("config.settings")
local Assets = require("core.assets")
local Input = require("core.input")
local Sfx = require("core.sfx")
local Manager = require("ui.manager")
local Menu = require("ui.menu")
local Buttons = require("ui.buttons")

local Pause = {}

local C = Config.ui.colors
local T = Config.text

function Pause:enter(gameplay)
    self.gameplay = gameplay

    self.menu = Menu.new({
        { label = T.resume, onClick = function() Manager.pop() end },
        { label = T.restart, onClick = function() Manager.pop(); gameplay:restart() end },
        { label = T.levelSelect, onClick = function() Manager.switch("level_select") end },
        { label = T.mainMenu, onClick = function() Manager.switch("main_menu") end },
    }, { y = 200, w = 280, h = 42, gap = 10 })
end

function Pause:update(dt)
    self.menu:update(dt)
end

function Pause:draw()
    Buttons.setColor(C.overlay)
    love.graphics.rectangle("fill", 0, 0, Config.screen.width, Config.screen.height)

    love.graphics.setFont(Assets.font(40))
    Buttons.setColor(C.text)
    love.graphics.printf(T.paused, 0, 120, Config.screen.width, "center")

    self.menu:draw()
end

function Pause:keypressed(key)
    if Input.matches("pause", key) then
        Sfx.play("click")
        Manager.pop()
        return
    end

    self.menu:keypressed(key)
end

function Pause:mousepressed(x, y, button)
    self.menu:mousepressed(x, y, button)
end

return Pause
