local Config = require("config.settings")
local Assets = require("core.assets")
local Input = require("core.input")
local Screen = require("core.screen")
local Save = require("core.save")
local Sfx = require("core.sfx")
local LevelLoader = require("game.level_loader")
local Hud = require("ui.hud")
local Manager = require("ui.manager")
local Menu = require("ui.menu")
local Buttons = require("ui.buttons")

local LevelSelect = {}

local C = Config.ui.colors

local COLUMNS = 5
local ROWS_PER_PAGE = 2
local CARD_W = 164
local CARD_H = 150
local GAP = 18
local TOP = 130
local HEADER_H = 60

function LevelSelect:enter()
    Sfx.playMusic("menu")

    self.cards = {}
    self.index = 1

    local total = LevelLoader.count()
    local left = (Config.screen.width - (COLUMNS * CARD_W + (COLUMNS - 1) * GAP)) / 2

    for i = 1, total do
        local column = (i - 1) % COLUMNS
        local row = math.floor((i - 1) / COLUMNS) % ROWS_PER_PAGE
        local data = LevelLoader.data(i)

        self.cards[i] = {
            index = i,
            page = math.floor((i - 1) / (COLUMNS * ROWS_PER_PAGE)),
            kind = data.kind,
            name = data.name,
            x = left + column * (CARD_W + GAP),
            y = TOP + row * (CARD_H + GAP),
            w = CARD_W,
            h = CARD_H,
            unlocked = Save.isUnlocked(i),
            record = Save.getLevel(i),
            shardTotal = LevelLoader.load(i).shardTotal,
            hover = 0,
        }
    end

    self.index = Save.firstUnfinished(total)
    self.pageCount = math.floor((total - 1) / (COLUMNS * ROWS_PER_PAGE)) + 1

    self.back = Menu.new({
        { label = Config.text.back, onClick = function() Manager.switch("main_menu") end },
    }, { x = 24, y = Config.screen.height - 64, w = 160, h = 40 })
    self.back.index = 0
end

function LevelSelect:launch(card)
    if card.unlocked then
        Sfx.play("click")
        Manager.switch("gameplay", card.index)
    else
        Sfx.play("deny")
    end
end

function LevelSelect:move(delta)
    local target = self.index + delta

    if target >= 1 and target <= #self.cards then
        self.index = target
        self.back.index = 0
        Sfx.play("hover")
    end
end

function LevelSelect:page()
    return self.cards[self.index].page
end

function LevelSelect:update(dt)
    local mouseX, mouseY = Screen.mouse()

    if self.lastX and (mouseX ~= self.lastX or mouseY ~= self.lastY) then
        for i, card in ipairs(self.cards) do
            if card.page == self:page() and Buttons.contains(card, mouseX, mouseY) and (self.index ~= i or self.back.index ~= 0) then
                self.index = i
                self.back.index = 0
                Sfx.play("hover")
            end
        end
    end

    self.lastX, self.lastY = mouseX, mouseY

    for i, card in ipairs(self.cards) do
        local target = (i == self.index and self.back.index == 0) and 1 or 0
        card.hover = card.hover + (target - card.hover) * math.min(1, dt * 12)
    end

    self.back:update(dt)
end

local function drawPreview(card)
    local medieval = Assets.image("assets/backgrounds/medieval/sky.png")
    local modern = Assets.image("assets/backgrounds/modern/sky.png")
    local half = card.w / 2
    local scale = 0.5

    love.graphics.setColor(1, 1, 1, card.unlocked and 1 or 0.3)

    if medieval then
        local quad = love.graphics.newQuad(160, 120, half / scale, HEADER_H / scale, medieval:getDimensions())
        love.graphics.draw(medieval, quad, card.x, card.y, 0, scale, scale)
    end

    if modern then
        local quad = love.graphics.newQuad(160, 300, half / scale, HEADER_H / scale, modern:getDimensions())
        love.graphics.draw(modern, quad, card.x + half, card.y, 0, scale, scale)
    end

    Buttons.setColor(C.accent2, card.unlocked and 0.9 or 0.3)
    love.graphics.rectangle("fill", card.x + half - 2, card.y, 4, HEADER_H)
end

local function drawLock(x, y)
    Buttons.setColor(C.textDim)
    love.graphics.rectangle("fill", x - 12, y - 4, 24, 20, 3, 3)
    love.graphics.setLineWidth(3)
    love.graphics.arc("line", "open", x, y - 4, 8, math.pi, math.pi * 2)
    love.graphics.setLineWidth(1)
end

function LevelSelect:drawCard(card, selected)
    local lift = card.hover * 4
    local border = selected and C.accent or { C.border[1], C.border[2], C.border[3], 0.3 }
    local fill = card.unlocked and C.panel or C.panelLocked

    Buttons.panel(card.x, card.y - lift, card.w, card.h, fill, border, 10)

    love.graphics.push()
    love.graphics.translate(0, -lift)

    drawPreview(card)

    love.graphics.setFont(Assets.font(28))
    Buttons.setColor(C.text, card.unlocked and 1 or 0.4)
    love.graphics.printf(tostring(card.index), card.x + 10, card.y + HEADER_H / 2 - 17, 60, "left")

    if card.kind then
        love.graphics.setFont(Assets.font(11))
        Buttons.setColor(card.kind == "guide" and C.good or C.accent2, card.unlocked and 1 or 0.4)
        love.graphics.printf(card.kind:upper(), card.x, card.y + 4, card.w - 8, "right")
    end

    love.graphics.setFont(Assets.font(13))
    Buttons.setColor(card.unlocked and C.text or C.textDim)
    love.graphics.printf(card.name:upper(), card.x + 6, card.y + HEADER_H + 8, card.w - 12, "center")

    love.graphics.setFont(Assets.font(14))

    if not card.unlocked then
        drawLock(card.x + card.w / 2, card.y + HEADER_H + 46)
        Buttons.setColor(C.textDim)
        love.graphics.printf(Config.text.locked, card.x, card.y + HEADER_H + 68, card.w, "center")
    elseif card.record then
        Buttons.setColor(C.good)
        love.graphics.printf(
            "BEST " .. Hud.formatTime(card.record.time),
            card.x, card.y + HEADER_H + 40, card.w, "center"
        )

        for i = 1, card.shardTotal do
            Buttons.setColor(Config.colors.shard, i <= card.record.shards and 1 or 0.25)
            local sx = card.x + card.w / 2 + (i - (card.shardTotal + 1) / 2) * 22
            local sy = card.y + HEADER_H + 70
            love.graphics.polygon("fill", sx, sy - 8, sx + 5, sy, sx, sy + 8, sx - 5, sy)
        end
    else
        Buttons.setColor(C.accent)
        love.graphics.printf("NEW", card.x, card.y + HEADER_H + 46, card.w, "center")
    end

    love.graphics.pop()
end

function LevelSelect:draw()
    local background = Assets.image(Config.ui.menuBackground)

    if background then
        love.graphics.setColor(0.35, 0.35, 0.45, 1)
        love.graphics.draw(background, 0, 0)
    end

    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", 0, 0, Config.screen.width, Config.screen.height)

    love.graphics.setFont(Assets.font(36))
    Buttons.setColor(C.text)
    love.graphics.printf("SELECT LEVEL", 0, 56, Config.screen.width, "center")

    for i, card in ipairs(self.cards) do
        if card.page == self:page() then
            self:drawCard(card, i == self.index and self.back.index == 0)
        end
    end

    if self.pageCount > 1 then
        love.graphics.setFont(Assets.font(14))
        Buttons.setColor(C.textDim)
        love.graphics.printf(
            "PAGE " .. (self:page() + 1) .. " / " .. self.pageCount,
            0, Config.screen.height - 40, Config.screen.width, "center"
        )
    end

    self.back:draw()
end

function LevelSelect:keypressed(key)
    if Input.matches("back", key) then
        Sfx.play("click")
        Manager.switch("main_menu")
        return
    end

    if self.back.index ~= 0 then
        if Input.matches("up", key) then
            self.back.index = 0
            Sfx.play("hover")
        elseif Input.matches("confirm", key) then
            self.back:activate(self.back.items[1])
        end
        return
    end

    if Input.matches("menuLeft", key) then
        self:move(-1)
    elseif Input.matches("menuRight", key) then
        self:move(1)
    elseif Input.matches("up", key) then
        self:move(-COLUMNS)
    elseif Input.matches("down", key) then
        if self.index + COLUMNS <= #self.cards then
            self:move(COLUMNS)
        else
            self.back.index = 1
            Sfx.play("hover")
        end
    elseif Input.matches("confirm", key) then
        self:launch(self.cards[self.index])
    end
end

function LevelSelect:mousepressed(x, y, button)
    if button ~= 1 then
        return
    end

    if self.back:mousepressed(x, y, button) then
        return
    end

    for _, card in ipairs(self.cards) do
        if card.page == self:page() and Buttons.contains(card, x, y) then
            self.index = card.index
            self:launch(card)
            return
        end
    end
end

return LevelSelect
