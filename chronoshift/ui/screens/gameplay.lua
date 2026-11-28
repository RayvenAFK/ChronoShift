local Input = require("core.input")
local Sfx = require("core.sfx")
local Game = require("game.game")
local Renderer = require("game.renderer")
local Hud = require("ui.hud")
local Manager = require("ui.manager")

local Gameplay = {}

function Gameplay:enter(levelIndex)
    Sfx.playMusic("game")

    self.game = Game.new(levelIndex)
    self.finished = false
end

function Gameplay:restart()
    self.game:restart()
    self.finished = false
end

function Gameplay:update(dt)
    self.game:update(dt)

    if self.game.levelComplete and not self.finished then
        self.finished = true
        Manager.push("level_complete", self.game:summary(), self)
    end
end

function Gameplay:draw()
    self.game:draw()
    Renderer.drawShiftEffect(self.game.shiftEffect, self.game.currentTimeline)
    Hud.draw(self.game)
end

function Gameplay:keypressed(key)
    if Input.matches("pause", key) then
        Sfx.play("click")
        Manager.push("pause", self)
        return
    end

    if Input.matches("restart", key) then
        self.finished = false
    end

    self.game:keypressed(key)
end

function Gameplay:keyreleased(key)
    self.game:keyreleased(key)
end

return Gameplay
