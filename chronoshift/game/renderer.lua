local Config = require("config.settings")
local Assets = require("core.assets")
local Tiles = require("game.tiles")
local Timeline = require("game.timeline")
local PlayerSprite = require("game.player_sprite")

local Renderer = {}
Renderer.__index = Renderer

local SCREEN_WIDTH = Config.screen.width
local SCREEN_HEIGHT = Config.screen.height
local LAYERS = { "sky", "distant", "foreground" }

local function setColor(color, alpha)
    love.graphics.setColor(color[1], color[2], color[3], alpha or color[4] or 1)
end

local function drawSprite(name, x, y, w, h)
    local image = Assets.image("assets/objects/" .. name .. ".png")

    if not image then
        return false
    end

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, x, y, 0, w / image:getWidth(), h / image:getHeight())

    return true
end

local Drawers = {}

function Drawers.elevator(object, theme, time)
    if drawSprite("elevator", object.x, object.y, object.w, object.h) then
        return
    end

    setColor(Config.colors.elevator)
    love.graphics.rectangle("fill", object.x, object.y, object.w, object.h)
    setColor({ 0.75, 0.95, 1 })
    love.graphics.rectangle("line", object.x, object.y, object.w, object.h)
    love.graphics.rectangle("fill", object.x + 8, object.y + 4, object.w - 16, 3)
end

function Drawers.mover(object, theme, time)
    if drawSprite("mover", object.x, object.y, object.w, object.h) then
        return
    end

    setColor(Config.colors.mover)
    love.graphics.rectangle("fill", object.x, object.y, object.w, object.h)
    setColor({ 1, 0.85, 1 })
    love.graphics.rectangle("line", object.x, object.y, object.w, object.h)
    love.graphics.rectangle("fill", object.x + 8, object.y + 4, object.w - 16, 3)
end

function Drawers.button(object, theme, time)
    local sink = object.pressed and 4 or 0

    if drawSprite("button", object.x, object.y + sink, object.w, object.h - sink) then
        return
    end

    setColor({ 0.2, 0.2, 0.25 })
    love.graphics.rectangle("fill", object.x - 2, object.y + 6, object.w + 4, 4)
    setColor(Config.colors.button, object.pressed and 0.5 or 1)
    love.graphics.rectangle("fill", object.x, object.y + sink, object.w, 6 - sink / 2, 2, 2)
end

function Drawers.door(object, theme, time)
    local height = object.fullHeight * (1 - object.openAmount)

    if height <= 0 then
        return
    end

    if drawSprite("door", object.x, object.y, object.w, height) then
        return
    end

    setColor(Config.colors.door, 0.9)
    love.graphics.rectangle("fill", object.x, object.y, object.w, height)
    setColor({ 1, 0.8, 0.9 })
    love.graphics.rectangle("line", object.x, object.y, object.w, height)

    for y = object.y + 10, object.y + height - 6, 16 do
        love.graphics.line(object.x + 6, y, object.x + object.w - 6, y)
    end
end

function Drawers.sign(object, theme, time, player)
    setColor({ 0.35, 0.25, 0.18 })
    love.graphics.rectangle("fill", object.x + 14, object.y + 10, 4, 22)
    setColor(theme.accent)
    love.graphics.rectangle("fill", object.x + 4, object.y + 2, 24, 14, 3, 3)
    setColor({ 0, 0, 0 })
    love.graphics.print("?", object.x + 12, object.y + 1)

    local distance = math.abs(player.x + player.w / 2 - (object.x + object.w / 2))

    if distance > 150 then
        return
    end

    local font = Assets.font(15)
    local width = font:getWidth(object.text) + 20

    love.graphics.setFont(font)
    setColor({ 0, 0, 0 }, 0.78)
    love.graphics.rectangle("fill", object.x + 16 - width / 2, object.y - 40, width, 28, 6, 6)
    setColor(theme.accent)
    love.graphics.rectangle("line", object.x + 16 - width / 2, object.y - 40, width, 28, 6, 6)
    setColor({ 1, 1, 1 })
    love.graphics.print(object.text, object.x + 16 - width / 2 + 10, object.y - 36)
end

local function drawSpike(spike)
    if drawSprite("spike", spike.cellX, spike.cellY, 32, 32) then
        return
    end

    local baseY = spike.flipped and spike.cellY or spike.cellY + 32
    local tipY = spike.flipped and spike.cellY + 18 or spike.cellY + 14

    for half = 0, 1 do
        local x = spike.cellX + half * 16

        setColor(Config.colors.spike)
        love.graphics.polygon("fill", x, baseY, x + 8, tipY, x + 16, baseY)
        setColor({ 1, 0.7, 0.7 })
        love.graphics.polygon("line", x, baseY, x + 8, tipY, x + 16, baseY)
    end
end

local function drawShard(shard, time)
    local cx = shard.x + shard.w / 2
    local cy = shard.y + shard.h / 2 + math.sin(time * 3 + shard.x) * 3

    if drawSprite("shard", cx - 12, cy - 12, 24, 24) then
        return
    end

    setColor(Config.colors.shard, 0.25 + 0.15 * math.sin(time * 4))
    love.graphics.circle("fill", cx, cy, 14)
    setColor(Config.colors.shard)
    love.graphics.polygon("fill", cx, cy - 10, cx + 7, cy, cx, cy + 10, cx - 7, cy)
    setColor({ 1, 1, 1 })
    love.graphics.polygon("line", cx, cy - 10, cx + 7, cy, cx, cy + 10, cx - 7, cy)
end

local function drawExit(exit, time)
    if drawSprite("exit", exit.x, exit.y, exit.w, exit.h) then
        return
    end

    local pulse = 0.5 + 0.5 * math.sin(time * 3)

    setColor(Config.colors.exit, 0.18 + 0.18 * pulse)
    love.graphics.rectangle("fill", exit.x - 8, exit.y - 8, exit.w + 16, exit.h + 16, 10, 10)

    setColor(Config.colors.exit)
    love.graphics.rectangle("fill", exit.x, exit.y, exit.w, exit.h, 6, 6)

    setColor({ 0.05, 0.08, 0.15 })
    love.graphics.rectangle("fill", exit.x + 5, exit.y + 8, exit.w - 10, exit.h - 8, 4, 4)

    setColor({ 1, 1, 1 }, 0.8)

    for i = 0, 2 do
        local angle = time * 2 + i * 2.1
        love.graphics.circle(
            "fill",
            exit.x + exit.w / 2 + math.cos(angle) * 6,
            exit.y + exit.h / 2 + math.sin(angle * 1.3) * 18,
            2
        )
    end
end

function Renderer.new()
    return setmetatable({ sprite = PlayerSprite.new() }, Renderer)
end

function Renderer:drawParallax(timeline, camera)
    local theme = Timeline.getTheme(timeline)

    love.graphics.setColor(1, 1, 1, 1)

    for _, name in ipairs(LAYERS) do
        local image = Assets.image("assets/backgrounds/" .. timeline .. "/" .. name .. ".png")

        if image then
            local width = image:getWidth()
            local offset = -((camera.x * theme.parallax[name]) % width)

            for x = offset, SCREEN_WIDTH, width do
                love.graphics.draw(image, x, 0)
            end
        end
    end
end

function Renderer:drawGhost(level, timeline)
    local other = Timeline.switch(timeline)
    local accent = Timeline.getTheme(other).accent
    local environment = level.timelines[other]

    setColor(accent, 0.07)

    for _, platform in ipairs(environment.platforms) do
        love.graphics.rectangle("fill", platform.x, platform.y, platform.w, platform.h)
    end

    for _, object in ipairs(environment.dynamicObjects) do
        if object.solid then
            love.graphics.rectangle("fill", object.x, object.y, object.w, object.h)
        end
    end

    setColor(accent, 0.28)

    for _, platform in ipairs(environment.platforms) do
        love.graphics.rectangle("line", platform.x + 0.5, platform.y + 0.5, platform.w - 1, platform.h - 1)
    end

    for _, object in ipairs(environment.dynamicObjects) do
        if object.solid then
            love.graphics.rectangle("line", object.x + 0.5, object.y + 0.5, object.w - 1, object.h - 1)
        end
    end
end

function Renderer:drawGrid(level)
    love.graphics.setColor(1, 1, 1, 0.08)

    for x = 0, level.width, Tiles.SIZE do
        love.graphics.line(x, 0, x, level.height)
    end

    for y = 0, level.height, Tiles.SIZE do
        love.graphics.line(0, y, level.width, y)
    end
end

function Renderer:drawTiles(environment, timeline, camera)
    local theme = Timeline.getTheme(timeline)
    local left = camera.x - Tiles.SIZE
    local right = camera.x + SCREEN_WIDTH

    for _, tile in ipairs(environment.tiles) do
        if tile.x >= left and tile.x <= right then
            local image = Tiles.image(timeline, tile.id)

            if image then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(image, tile.x, tile.y)
            else
                setColor(tile.color)
                love.graphics.rectangle("fill", tile.x, tile.y, tile.w, tile.h)
                setColor(theme.platformEdge, 0.5)
                love.graphics.rectangle("line", tile.x, tile.y, tile.w, tile.h)
            end
        end
    end
end

function Renderer:drawWorld(level, player, timeline, camera, time)
    local theme = Timeline.getTheme(timeline)
    local environment = level.timelines[timeline]

    love.graphics.clear(theme.background[1], theme.background[2], theme.background[3])

    self:drawParallax(timeline, camera)

    love.graphics.push()
    love.graphics.translate(-math.floor(camera.x), -math.floor(camera.y))

    if Config.showGrid then
        self:drawGrid(level)
    end

    if Config.ghostOtherWorld then
        self:drawGhost(level, timeline)
    end

    self:drawTiles(environment, timeline, camera)

    for _, object in ipairs(environment.dynamicObjects) do
        Drawers[object.type](object, theme, time, player)
    end

    for _, spike in ipairs(environment.spikes) do
        drawSpike(spike)
    end

    for _, shard in ipairs(environment.shards) do
        if not shard.collected then
            drawShard(shard, time)
        end
    end

    if environment.exit then
        drawExit(environment.exit, time)
    end

    self.sprite:draw(player)

    love.graphics.pop()
end

function Renderer.drawShiftEffect(amount, timeline)
    if amount <= 0 then
        return
    end

    local progress = amount / Config.shift.effectTime
    local accent = Timeline.getTheme(timeline).accent

    setColor(accent, 0.35 * progress)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)

    for i = 1, 10 do
        local y = love.math.random(0, SCREEN_HEIGHT)
        local x = love.math.random(-60, SCREEN_WIDTH - 200)
        local width = love.math.random(120, 520)
        local height = love.math.random(2, 9)

        if i % 2 == 0 then
            love.graphics.setColor(0, 1, 1, 0.7 * progress)
        else
            love.graphics.setColor(1, 0, 0.8, 0.7 * progress)
        end

        love.graphics.rectangle("fill", x, y, width, height)
    end
end

return Renderer
