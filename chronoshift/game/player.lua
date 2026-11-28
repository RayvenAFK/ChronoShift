local Config = require("config.settings")
local Collision = require("game.collision")

local Player = {}

function Player.new(x, y)
    local cfg = Config.player

    return {
        x = x,
        y = y,
        w = cfg.width,
        h = cfg.height,

        vx = 0,
        vy = 0,

        grounded = false,
        groundedOn = nil,
        facing = 1,

        coyote = 0,
        jumpBuffer = 0,
        justJumped = false,
        justLanded = false,

        animTimer = 0,
        landTimer = 0,
    }
end

function Player.update(player, dt, level, timeline, direction)
    local cfg = Config.player
    local solids = Collision.getSolids(level, timeline)
    local wasGrounded = player.grounded

    player.animTimer = player.animTimer + dt
    player.landTimer = math.max(0, player.landTimer - dt)
    player.jumpBuffer = math.max(0, player.jumpBuffer - dt)
    player.justJumped = false
    player.justLanded = false

    if player.grounded then
        player.coyote = cfg.coyoteTime
    else
        player.coyote = math.max(0, player.coyote - dt)
    end

    player.vx = direction * cfg.speed

    if direction ~= 0 then
        player.facing = direction
    end

    local carrier = nil

    if player.groundedOn then
        for _, solid in ipairs(solids) do
            if solid == player.groundedOn then
                carrier = solid
                break
            end
        end
    end

    if carrier then
        player.x = player.x + (carrier.deltaX or 0)
        player.y = player.y + (carrier.deltaY or 0)
    else
        player.groundedOn = nil
    end

    player.x = player.x + player.vx * dt

    for _, solid in ipairs(solids) do
        if Collision.overlaps(player, solid) then
            if player.vx > 0 then
                player.x = solid.x - player.w
            elseif player.vx < 0 then
                player.x = solid.x + solid.w
            end
        end
    end

    if player.jumpBuffer > 0 and player.coyote > 0 then
        player.vy = cfg.jumpForce
        player.grounded = false
        player.groundedOn = nil
        player.jumpBuffer = 0
        player.coyote = 0
        player.landTimer = 0
        player.justJumped = true
    end

    local previousY = player.y
    local previousVy = player.vy

    player.vy = math.min(cfg.maxFall, player.vy + cfg.gravity * dt)
    player.y = player.y + player.vy * dt

    player.grounded = false
    player.groundedOn = nil

    for _, solid in ipairs(solids) do
        if Collision.overlaps(player, solid) then
            local previousBottom = previousY + player.h
            local previousTop = previousY

            if previousVy >= 0 and previousBottom <= solid.y + 8 then
                player.y = solid.y - player.h
                player.vy = 0
                player.grounded = true
                player.groundedOn = solid
            elseif previousVy < 0 and previousTop >= solid.y + solid.h - 8 then
                player.y = solid.y + solid.h
                player.vy = 0
            end
        end
    end

    if player.grounded and not wasGrounded then
        player.landTimer = 0.15
        player.justLanded = true
    end

    player.x = math.max(0, math.min(player.x, level.width - player.w))
end

function Player.jump(player)
    player.jumpBuffer = Config.player.jumpBuffer
end

function Player.cutJump(player)
    if player.vy < 0 then
        player.vy = player.vy * Config.player.jumpCut
    end
end

function Player.reset(player, x, y)
    player.x = x
    player.y = y

    player.vx = 0
    player.vy = 0

    player.grounded = false
    player.groundedOn = nil

    player.coyote = 0
    player.jumpBuffer = 0
    player.animTimer = 0
    player.landTimer = 0
end

return Player
