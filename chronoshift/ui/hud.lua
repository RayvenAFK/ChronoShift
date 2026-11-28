local Config = require("config.settings")
local Assets = require("core.assets")
local Timeline = require("game.timeline")
local Buttons = require("ui.buttons")

local Hud = {}

local C = Config.ui.colors

function Hud.formatTime(seconds)
    local minutes = math.floor(seconds / 60)

    return string.format("%d:%04.1f", minutes, seconds - minutes * 60)
end

local function drawShardIcon(x, y, collected)
    Buttons.setColor(Config.colors.shard, collected and 1 or 0.3)
    love.graphics.polygon("fill", x, y - 9, x + 6, y, x, y + 9, x - 6, y)
end

function Hud.draw(game)
    local theme = Timeline.getTheme(game.currentTimeline)
    local small = Assets.font(16)
    local medium = Assets.font(20)

    Buttons.panel(14, 14, 300, 66, C.panel, theme.accent)

    love.graphics.setFont(medium)
    Buttons.setColor(C.text)
    love.graphics.print(game.level.name, 28, 20)

    love.graphics.setFont(small)
    Buttons.setColor(theme.accent)
    love.graphics.print(Timeline.getName(game.currentTimeline), 28, 50)

    Buttons.panel(Config.screen.width - 214, 14, 200, 66, C.panel, C.border)

    love.graphics.setFont(medium)
    Buttons.setColor(C.text)
    love.graphics.printf(Hud.formatTime(game.time), Config.screen.width - 214, 20, 186, "right")

    for i = 1, game.level.shardTotal do
        drawShardIcon(Config.screen.width - 214 + 22 + (i - 1) * 20, 62, i <= game.shards)
    end

    love.graphics.setFont(small)
    Buttons.setColor(C.textDim)
    love.graphics.printf(Config.text.controls, 0, Config.screen.height - 28, Config.screen.width, "center")

    if game.level.hint and game.time < Config.hud.hintTime then
        local alpha = math.min(1, (Config.hud.hintTime - game.time) / 1.5)

        Buttons.panel(180, 92, Config.screen.width - 360, 36, { 0, 0, 0, 0.55 * alpha })
        love.graphics.setFont(small)
        Buttons.setColor(C.text, alpha)
        love.graphics.printf(game.level.hint, 190, 100, Config.screen.width - 380, "center")
    end

    if game.message then
        local alpha = math.min(1, game.messageTimer / 0.5)

        love.graphics.setFont(medium)
        Buttons.setColor({ 1, 0.85, 0.4 }, alpha)
        love.graphics.printf(game.message, 0, 146, Config.screen.width, "center")
    end
end

return Hud
