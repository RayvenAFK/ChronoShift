local Config = require("config.settings")
local Input = require("core.input")
local Sfx = require("core.sfx")
local Player = require("game.player")
local Camera = require("game.camera")
local Collision = require("game.collision")
local Renderer = require("game.renderer")
local Timeline = require("game.timeline")
local PuzzleObjects = require("game.puzzle_objects")
local LevelLoader = require("game.level_loader")

local Game = {}
Game.__index = Game

local SCREEN_WIDTH = Config.screen.width
local SCREEN_HEIGHT = Config.screen.height

function Game.new(levelIndex)
    local self = setmetatable({}, Game)

    self.levelIndex = levelIndex
    self.player = Player.new(0, 0)
    self.cameras = {
        [Timeline.PAST] = Camera.new(),
        [Timeline.FUTURE] = Camera.new(),
    }
    self.renderer = Renderer.new()

    self:restart()

    return self
end

function Game:restart()
    self.level = LevelLoader.load(self.levelIndex)

    Player.reset(self.player, self.level.playerStart.x, self.level.playerStart.y)

    self.currentTimeline = self.level.startWorld
    self.levelComplete = false
    self.time = 0
    self.deaths = 0
    self.shards = 0
    self.message = nil
    self.messageTimer = 0
    self.shiftEffect = 0

    for _, camera in pairs(self.cameras) do
        Camera.snap(camera, self.player, self.level, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
end

function Game:say(text)
    self.message = text
    self.messageTimer = Config.hud.messageTime
end

function Game:respawn()
    Player.reset(self.player, self.level.playerStart.x, self.level.playerStart.y)

    self.deaths = self.deaths + 1
    self:say(Config.text.respawn)
    Sfx.play("death")
end

function Game:switchTimeline()
    local newTimeline = Timeline.switch(self.currentTimeline)

    for _, solid in ipairs(Collision.getSolids(self.level, newTimeline)) do
        if Collision.overlaps(self.player, solid) then
            self:say(Config.text.shiftBlocked)
            Sfx.play("deny")
            return false
        end
    end

    self.currentTimeline = newTimeline
    self.player.grounded = false
    self.player.groundedOn = nil
    self.shiftEffect = Config.shift.effectTime

    self:say("Shifted to " .. Timeline.getName(newTimeline))
    Sfx.play("shift")

    return true
end

function Game:step(dt, direction)
    if self.levelComplete then
        return
    end

    self.time = self.time + dt
    self.messageTimer = math.max(0, self.messageTimer - dt)
    self.shiftEffect = math.max(0, self.shiftEffect - dt)

    if self.messageTimer == 0 then
        self.message = nil
    end

    local events = PuzzleObjects.update(self.level, self.player, dt, self.currentTimeline)

    for _ in ipairs(events) do
        Sfx.play("button")
    end

    Player.update(self.player, dt, self.level, self.currentTimeline, direction)

    if self.player.justJumped then
        Sfx.play("jump")
    end

    for _, camera in pairs(self.cameras) do
        Camera.update(camera, self.player, self.level, SCREEN_WIDTH, SCREEN_HEIGHT, dt)
    end

    local environment = self.level.timelines[self.currentTimeline]

    for _, spike in ipairs(environment.spikes) do
        if Collision.overlaps(self.player, spike) then
            self:respawn()
            return
        end
    end

    if self.player.y > self.level.height + 100 then
        self:respawn()
        return
    end

    for _, shard in ipairs(environment.shards) do
        if not shard.collected and Collision.overlaps(self.player, shard) then
            shard.collected = true
            self.shards = self.shards + 1
            Sfx.play("shard")
        end
    end

    if environment.exit and Collision.overlaps(self.player, environment.exit) then
        self.levelComplete = true
        Sfx.play("complete")
    end
end

function Game:update(dt)
    self:step(math.min(dt, 1 / 30), Input.axis())
end

function Game:keypressed(key)
    if Input.matches("restart", key) then
        self:restart()
        return
    end

    if self.levelComplete then
        return
    end

    if Input.matches("jump", key) then
        Player.jump(self.player)
    end

    if Input.matches("shift", key) then
        self:switchTimeline()
    end
end

function Game:keyreleased(key)
    if Input.matches("jump", key) then
        Player.cutJump(self.player)
    end
end

function Game:summary()
    return {
        index = self.levelIndex,
        name = self.level.name,
        time = self.time,
        deaths = self.deaths,
        shards = self.shards,
        shardTotal = self.level.shardTotal,
    }
end

function Game:draw()
    local camera = self.cameras[self.currentTimeline]

    self.renderer:drawWorld(self.level, self.player, self.currentTimeline, camera, love.timer.getTime())
end

return Game
