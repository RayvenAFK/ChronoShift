local Config = require("config.settings")
local Assets = require("core.assets")
local Input = require("core.input")
local Sfx = require("core.sfx")
local Manager = require("ui.manager")
local Buttons = require("ui.buttons")

local Credits = {}

local C = Config.ui.colors

local HEADING_SIZE = 26
local LINE_SIZE = 20
local SECTION_GAP = 56
local LINE_GAP = 30

function Credits:enter()
    Sfx.playMusic("menu")
    self.scroll = 0
    self.height = 0

    for _, section in ipairs(Config.credits) do
        self.height = self.height + SECTION_GAP + HEADING_SIZE + #section.lines * LINE_GAP
    end
end

function Credits:update(dt)
    local speed = Config.ui.creditsSpeed

    if love.keyboard.isDown("down") or love.keyboard.isDown("s") then
        speed = speed * 4
    end

    local limit = self.height + Config.screen.height / 2

    self.scroll = math.min(limit, self.scroll + speed * dt)
end

function Credits:draw()
    local background = Assets.image(Config.ui.menuBackground)

    if background then
        love.graphics.setColor(0.3, 0.3, 0.4, 1)
        love.graphics.draw(background, 0, 0)
    end

    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", 0, 0, Config.screen.width, Config.screen.height)

    local y = Config.screen.height - self.scroll

    for _, section in ipairs(Config.credits) do
        love.graphics.setFont(Assets.font(HEADING_SIZE))
        Buttons.setColor(C.accent)
        love.graphics.printf(section.heading, 0, y, Config.screen.width, "center")
        y = y + HEADING_SIZE + 10

        love.graphics.setFont(Assets.font(LINE_SIZE))
        Buttons.setColor(C.text)

        for _, line in ipairs(section.lines) do
            love.graphics.printf(line, 0, y, Config.screen.width, "center")
            y = y + LINE_GAP
        end

        y = y + SECTION_GAP - 10
    end

    love.graphics.setFont(Assets.font(14))
    Buttons.setColor(C.textDim)
    love.graphics.printf("ESC - back    DOWN - faster", 0, Config.screen.height - 26, Config.screen.width, "center")
end

function Credits:leave()
    Sfx.play("click")
end

function Credits:keypressed(key)
    if Input.matches("back", key) or Input.matches("confirm", key) then
        Manager.switch("main_menu")
    end
end

function Credits:mousepressed()
    Manager.switch("main_menu")
end

return Credits
