local Config = require("config.settings")
local Assets = require("core.assets")
local Input = require("core.input")
local Save = require("core.save")
local Screen = require("core.screen")
local Sfx = require("core.sfx")
local Manager = require("ui.manager")
local Menu = require("ui.menu")
local Buttons = require("ui.buttons")

local Settings = {}

local C = Config.ui.colors

local function slider(label, key)
    return {
        kind = "slider",
        label = label,
        get = function() return Save.data.settings[key] end,
        set = function(value)
            Save.data.settings[key] = value
            Sfx.applyVolumes()
        end,
    }
end

local function toggle(label, key, onChange)
    return {
        kind = "toggle",
        label = label,
        get = function() return Save.data.settings[key] end,
        set = function(value)
            Save.data.settings[key] = value

            if onChange then
                onChange(value)
            end
        end,
    }
end

function Settings:enter()
    self.menu = Menu.new({
        slider("MASTER VOLUME", "master"),
        slider("SOUND EFFECTS", "sfx"),
        slider("MUSIC", "music"),
        toggle("FULLSCREEN", "fullscreen", Screen.setFullscreen),
        toggle("GLITCH EFFECTS", "glitch"),
        { label = Config.text.back, onClick = function() Manager.switch("main_menu") end },
    }, { x = 240, y = 140, w = 480, h = 42, gap = 10 })
end

function Settings:leave()
    Save.write()
end

function Settings:update(dt)
    self.menu:update(dt)
end

function Settings:draw()
    local background = Assets.image(Config.ui.menuBackground)

    if background then
        love.graphics.setColor(0.35, 0.35, 0.45, 1)
        love.graphics.draw(background, 0, 0)
    end

    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", 0, 0, Config.screen.width, Config.screen.height)

    love.graphics.setFont(Assets.font(36))
    Buttons.setColor(C.text)
    love.graphics.printf(Config.text.settings, 0, 60, Config.screen.width, "center")

    self.menu:draw()
end

function Settings:keypressed(key)
    if Input.matches("back", key) then
        Sfx.play("click")
        Manager.switch("main_menu")
        return
    end

    self.menu:keypressed(key)
end

function Settings:mousepressed(x, y, button)
    self.menu:mousepressed(x, y, button)
end

function Settings:mousereleased(x, y, button)
    self.menu:mousereleased(x, y, button)
end

return Settings
