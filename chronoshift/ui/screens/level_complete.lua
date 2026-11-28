local Config = require("config.settings")
local Assets = require("core.assets")
local Input = require("core.input")
local Save = require("core.save")
local Sfx = require("core.sfx")
local LevelLoader = require("game.level_loader")
local Hud = require("ui.hud")
local Manager = require("ui.manager")
local Menu = require("ui.menu")
local Buttons = require("ui.buttons")

local LevelComplete = {}

local C = Config.ui.colors
local T = Config.text

function LevelComplete:enter(summary, gameplay)
    self.summary = summary
    self.age = 0
    self.newBest = Save.recordLevel(summary.index, summary.time, summary.shards)

    local isLast = summary.index >= LevelLoader.count()
    local items = {}

    if isLast then
        table.insert(items, { label = T.credits, onClick = function() Manager.switch("credits") end })
    else
        table.insert(items, {
            label = T.nextLevel,
            onClick = function() Manager.switch("gameplay", summary.index + 1) end,
        })
    end

    table.insert(items, { label = T.replay, onClick = function() Manager.switch("gameplay", summary.index) end })
    table.insert(items, { label = T.levelSelect, onClick = function() Manager.switch("level_select") end })

    self.menu = Menu.new(items, { y = 330, w = 280, h = 42, gap = 10 })
end

function LevelComplete:update(dt)
    self.age = self.age + dt
    self.menu:update(dt)
end

function LevelComplete:draw()
    local w = Config.screen.width
    local s = self.summary

    Buttons.setColor(C.overlay)
    love.graphics.rectangle("fill", 0, 0, w, Config.screen.height)

    love.graphics.setFont(Assets.font(40))
    Buttons.setColor(C.good)
    love.graphics.printf(T.levelComplete, 0, 70, w, "center")

    love.graphics.setFont(Assets.font(18))
    Buttons.setColor(C.textDim)
    love.graphics.printf(s.name, 0, 124, w, "center")

    love.graphics.setFont(Assets.font(22))
    Buttons.setColor(C.text)
    love.graphics.printf("TIME  " .. Hud.formatTime(s.time), 0, 180, w, "center")
    love.graphics.printf("SHARDS  " .. s.shards .. " / " .. s.shardTotal, 0, 216, w, "center")
    love.graphics.printf("DEATHS  " .. s.deaths, 0, 252, w, "center")

    if self.newBest then
        love.graphics.setFont(Assets.font(18))
        Buttons.setColor(Config.colors.shard, 0.6 + 0.4 * math.sin(self.age * 6))
        love.graphics.printf("NEW BEST TIME", 0, 290, w, "center")
    end

    self.menu:draw()
end

function LevelComplete:keypressed(key)
    if Input.matches("restart", key) then
        Manager.switch("gameplay", self.summary.index)
        return
    end

    self.menu:keypressed(key)
end

function LevelComplete:mousepressed(x, y, button)
    self.menu:mousepressed(x, y, button)
end

return LevelComplete
