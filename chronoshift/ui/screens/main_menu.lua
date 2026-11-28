local Config = require("config.settings")
local Assets = require("core.assets")
local Save = require("core.save")
local Sfx = require("core.sfx")
local LevelLoader = require("game.level_loader")
local Manager = require("ui.manager")
local Menu = require("ui.menu")
local Buttons = require("ui.buttons")

local MainMenu = {}

local C = Config.ui.colors
local T = Config.text

function MainMenu:enter()
    Sfx.playMusic("menu")

    self.time = 0
    self.glitch = { timer = 2, strips = {} }

    self.menu = Menu.new({
        {
            label = T.play,
            onClick = function()
                Manager.switch("gameplay", Save.firstUnfinished(LevelLoader.count()))
            end,
        },
        { label = T.levelSelect, onClick = function() Manager.switch("level_select") end },
        { label = T.settings, onClick = function() Manager.switch("settings") end },
        { label = T.credits, onClick = function() Manager.switch("credits") end },
        { label = T.quit, onClick = function() love.event.quit() end },
    }, { y = 252, h = 40, gap = 8, w = 260 })
end

function MainMenu:updateGlitch(dt)
    local glitch = self.glitch

    glitch.timer = glitch.timer - dt

    if glitch.timer <= 0 then
        glitch.timer = love.math.random(15, 35) / 10
        glitch.strips = {}

        for _ = 1, love.math.random(2, 4) do
            table.insert(glitch.strips, {
                y = love.math.random(0, Config.screen.height - 40),
                h = love.math.random(6, 36),
                offset = love.math.random(-40, 40),
            })
        end

        glitch.show = 0.14
    end

    if glitch.show then
        glitch.show = glitch.show - dt

        if glitch.show <= 0 then
            glitch.show = nil
            glitch.strips = {}
        end
    end
end

function MainMenu:update(dt)
    self.time = self.time + dt
    self.menu:update(dt)

    if Save.data.settings.glitch then
        self:updateGlitch(dt)
    end
end

function MainMenu:draw()
    local background = Assets.image(Config.ui.menuBackground)

    love.graphics.setColor(1, 1, 1, 1)

    if background then
        love.graphics.draw(background, 0, 0)

        for _, strip in ipairs(self.glitch.strips) do
            local quad = love.graphics.newQuad(0, strip.y, Config.screen.width, strip.h, background:getDimensions())

            love.graphics.setColor(0.6, 1, 1, 0.9)
            love.graphics.draw(background, quad, strip.offset, strip.y)
        end
    else
        love.graphics.clear(0.04, 0.05, 0.10)
    end

    Buttons.panel(self.menu.items[1].x - 24, self.menu.items[1].y - 16, 308, 5 * 48 + 24, { 0, 0, 0, 0.35 }, nil, 12)

    self.menu:draw()

    love.graphics.setFont(Assets.font(14))
    Buttons.setColor(C.text, 0.8)
    love.graphics.print(Config.version, 12, Config.screen.height - 24)
    love.graphics.printf("UP/DOWN + ENTER  or  MOUSE", 0, Config.screen.height - 24, Config.screen.width - 12, "right")
end

function MainMenu:keypressed(key)
    self.menu:keypressed(key)
end

function MainMenu:mousepressed(x, y, button)
    self.menu:mousepressed(x, y, button)
end

return MainMenu
