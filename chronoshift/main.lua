local Config = require("config.settings")
local Input = require("core.input")
local Save = require("core.save")
local Screen = require("core.screen")
local Sfx = require("core.sfx")
local Manager = require("ui.manager")

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    love.window.setTitle(Config.title)

    Save.load()
    Screen.resize(love.graphics.getDimensions())

    if Save.data.settings.fullscreen then
        Screen.setFullscreen(true)
    end

    Sfx.load()
    Sfx.applyVolumes()

    Manager.register("main_menu", require("ui.screens.main_menu"))
    Manager.register("level_select", require("ui.screens.level_select"))
    Manager.register("settings", require("ui.screens.settings"))
    Manager.register("credits", require("ui.screens.credits"))
    Manager.register("gameplay", require("ui.screens.gameplay"))
    Manager.register("pause", require("ui.screens.pause"))
    Manager.register("level_complete", require("ui.screens.level_complete"))

    Manager.start("main_menu")
end

function love.update(dt)
    Manager.update(dt)
end

function love.draw()
    Screen.begin()
    Manager.draw()
    Screen.finish()
end

function love.keypressed(key)
    if Input.matches("fullscreen", key) then
        local settings = Save.data.settings

        settings.fullscreen = not settings.fullscreen
        Screen.setFullscreen(settings.fullscreen)
        Save.write()
        return
    end

    Manager.input("keypressed", key)
end

function love.keyreleased(key)
    Manager.input("keyreleased", key)
end

function love.mousepressed(x, y, button)
    local vx, vy = Screen.toVirtual(x, y)

    Manager.input("mousepressed", vx, vy, button)
end

function love.mousereleased(x, y, button)
    local vx, vy = Screen.toVirtual(x, y)

    Manager.input("mousereleased", vx, vy, button)
end

function love.resize(width, height)
    Screen.resize(width, height)
end

function love.quit()
    Save.write()
end
