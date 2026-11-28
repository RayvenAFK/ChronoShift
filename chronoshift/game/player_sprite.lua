local Config = require("config.settings")
local Save = require("core.save")
local Assets = require("core.assets")

local PlayerSprite = {}
PlayerSprite.__index = PlayerSprite

local SPRITESHEET = "assets/player/player.png"
local FRAME_SIZE = 32
local DRAW_SCALE = 5

local ANIMATION_SPEED = 0.16
local IDLE_SPEED = 0.4

local ROW_IDLE, ROW_WALK, ROW_JUMP, ROW_FALL = 1, 2, 3, 4

local FRAME_BOUNDS = {
    { { 18, 12, 24, 25 }, { 14, 13, 20, 25 }, { 9, 12, 15, 25 }, { 4, 13, 10, 25 } },
    { { 17, 12, 25, 25 }, { 13, 13, 22, 26 }, { 7, 12, 15, 25 }, { 3, 13, 12, 26 } },
    { { 19, 13, 25, 26 }, { 13, 12, 22, 24 }, { 6, 9, 16, 21 }, { 2, 8, 12, 20 } },
    { { 16, 10, 26, 22 }, { 12, 12, 22, 24 }, { 8, 13, 17, 25 }, { 4, 12, 10, 25 } },
}

local function setColor(r, g, b, a)
    love.graphics.setColor(r, g, b, a or 1)
end

function PlayerSprite.new()
    local self = setmetatable({ image = Assets.image(SPRITESHEET), quads = {} }, PlayerSprite)

    if self.image then
        local imageWidth, imageHeight = self.image:getDimensions()

        for row = 1, 4 do
            self.quads[row] = {}

            for column = 1, 4 do
                self.quads[row][column] = love.graphics.newQuad(
                    (column - 1) * FRAME_SIZE,
                    (row - 1) * FRAME_SIZE,
                    FRAME_SIZE,
                    FRAME_SIZE,
                    imageWidth,
                    imageHeight
                )
            end
        end
    end

    return self
end

function PlayerSprite:getAnimation(player)
    local timer = player.animTimer or 0

    if player.grounded and math.abs(player.vx) <= 1 then
        return ROW_IDLE, math.floor(timer / IDLE_SPEED) % 4 + 1
    end

    if player.grounded then
        return ROW_WALK, math.floor(timer / ANIMATION_SPEED) % 4 + 1
    end

    if player.vy < 0 then
        return ROW_JUMP, math.floor(timer / ANIMATION_SPEED) % 4 + 1
    end

    return ROW_FALL, math.floor(timer / ANIMATION_SPEED) % 4 + 1
end

function PlayerSprite:getPosition(player, row, frame)
    local bounds = FRAME_BOUNDS[row][frame]
    local visibleCenterX = (bounds[1] + bounds[3]) / 2

    local drawX = player.x + player.w / 2 - visibleCenterX * DRAW_SCALE
    local drawY = player.y + player.h - bounds[4] * DRAW_SCALE

    return drawX, drawY, visibleCenterX
end

function PlayerSprite:drawFrame(player, row, frame, offsetX, offsetY, r, g, b, alpha)
    local drawX, drawY, visibleCenterX = self:getPosition(player, row, frame)
    local scaleX = DRAW_SCALE

    if player.facing == -1 then
        drawX = player.x + player.w / 2 + (FRAME_SIZE - visibleCenterX) * DRAW_SCALE
        scaleX = -DRAW_SCALE
    end

    setColor(r, g, b, alpha)

    love.graphics.draw(
        self.image,
        self.quads[row][frame],
        drawX + (offsetX or 0),
        drawY + (offsetY or 0),
        0,
        scaleX,
        DRAW_SCALE
    )
end

function PlayerSprite:drawGlitch(player, row, frame)
    local cfg = Config.glitch
    local timer = love.timer.getTime()
    local phase = timer % cfg.interval

    if phase > cfg.duration then
        return
    end

    local progress = phase / cfg.duration
    local intensity = 1 - progress
    local alpha = 0.95 * intensity
    local shift = 12 + 12 * math.sin(timer * 75)
    local upward = -12 - 8 * intensity

    self:drawFrame(player, row, frame, -shift, upward, 0, 1, 1, alpha)
    self:drawFrame(player, row, frame, shift, upward - 5, 1, 0, 0.85, alpha)
    self:drawFrame(player, row, frame, 0, upward - 10, 1, 1, 1, alpha * 0.5)

    local bounds = FRAME_BOUNDS[row][frame]
    local _, drawY = self:getPosition(player, row, frame)
    local visibleWidth = (bounds[3] - bounds[1]) * DRAW_SCALE
    local visibleHeight = (bounds[4] - bounds[2]) * DRAW_SCALE
    local left = player.x + player.w / 2 - visibleWidth / 2

    setColor(0, 1, 1, alpha)
    love.graphics.rectangle("fill", left - shift, drawY - 12 + visibleHeight * 0.20, visibleWidth + 30, 5)

    setColor(1, 0, 0.8, alpha)
    love.graphics.rectangle("fill", left + shift, drawY - 5 + visibleHeight * 0.45, visibleWidth + 24, 6)

    setColor(1, 1, 1, alpha * 0.9)
    love.graphics.rectangle("fill", left - 5, drawY - 15 + visibleHeight * 0.10, visibleWidth + 15, 3)

    if progress < 0.15 then
        setColor(1, 1, 1, 0.75)
        love.graphics.rectangle("fill", left - 10, drawY - 8, visibleWidth + 20, 4)
    end
end

function PlayerSprite:draw(player)
    if not self.image then
        setColor(1, 1, 1)
        love.graphics.rectangle("fill", player.x, player.y, player.w, player.h)
        return
    end

    local row, frame = self:getAnimation(player)

    self:drawFrame(player, row, frame, 0, 0, 1, 1, 1, 1)

    if Save.data.settings.glitch then
        self:drawGlitch(player, row, frame)
    end
end

return PlayerSprite
