local Collision = require("game.collision")
local Timeline = require("game.timeline")

local PuzzleObjects = {}

local function approach(value, target, amount)
    if value < target then
        return math.min(target, value + amount)
    end

    return math.max(target, value - amount)
end

local Types = {}

Types.elevator = {
    build = function(def, ts)
        return {
            x = def.col * ts,
            y = def.row * ts,
            w = (def.width or 3) * ts,
            h = 16,
            targetY = def.toRow * ts,
            speed = def.speed or 75,
            activated = false,
            solid = true,
        }
    end,

    update = function(object, context)
        if context.player.groundedOn == object then
            object.activated = true
        end

        if object.activated and object.y ~= object.targetY then
            local previous = object.y
            object.y = approach(object.y, object.targetY, object.speed * context.dt)
            object.deltaY = object.y - previous
        end
    end,
}

Types.mover = {
    build = function(def, ts)
        return {
            x = def.col * ts,
            y = def.row * ts,
            w = (def.width or 3) * ts,
            h = 16,
            fromX = def.col * ts,
            fromY = def.row * ts,
            toX = (def.toCol or def.col) * ts,
            toY = (def.toRow or def.row) * ts,
            speed = def.speed or 70,
            pause = def.pause or 1,
            wait = 0,
            forward = true,
            solid = true,
        }
    end,

    update = function(object, context)
        if object.wait > 0 then
            object.wait = object.wait - context.dt
            return
        end

        local targetX = object.forward and object.toX or object.fromX
        local targetY = object.forward and object.toY or object.fromY
        local dx = targetX - object.x
        local dy = targetY - object.y
        local distance = math.sqrt(dx * dx + dy * dy)
        local step = object.speed * context.dt

        if distance <= step then
            object.deltaX = dx
            object.deltaY = dy
            object.x = targetX
            object.y = targetY
            object.forward = not object.forward
            object.wait = object.pause
        else
            object.deltaX = dx / distance * step
            object.deltaY = dy / distance * step
            object.x = object.x + object.deltaX
            object.y = object.y + object.deltaY
        end
    end,
}

Types.button = {
    build = function(def, ts)
        return {
            x = def.col * ts + 4,
            y = def.row * ts + ts - 10,
            w = ts - 8,
            h = 10,
            id = def.id,
            pressed = false,
            solid = false,
        }
    end,

    update = function(object, context)
        if object.pressed or context.timeline ~= object.world then
            return
        end

        if Collision.overlaps(context.player, object) then
            object.pressed = true
            context.level.flags[object.id] = true
            table.insert(context.events, "button")
        end
    end,
}

Types.door = {
    build = function(def, ts)
        return {
            x = def.col * ts,
            y = def.row * ts,
            w = ts,
            h = (def.height or 3) * ts,
            fullHeight = (def.height or 3) * ts,
            id = def.id,
            open = false,
            openAmount = 0,
            solid = true,
        }
    end,

    update = function(object, context)
        if not object.open and context.level.flags[object.id] then
            object.open = true
            object.solid = false
        end

        if object.open then
            object.openAmount = math.min(1, object.openAmount + context.dt / 0.5)
        end
    end,
}

Types.sign = {
    build = function(def, ts)
        return {
            x = def.col * ts,
            y = def.row * ts,
            w = ts,
            h = ts,
            text = def.text,
            solid = false,
        }
    end,

    update = function() end,
}

function PuzzleObjects.build(level, definitions, ts)
    for _, def in ipairs(definitions or {}) do
        local kind = Types[def.type]
        local environment = level.timelines[def.world]

        if not kind then
            error("Unknown object type: " .. tostring(def.type))
        end

        if not environment then
            error("Unknown world for object: " .. tostring(def.world))
        end

        local object = kind.build(def, ts)
        object.type = def.type
        object.world = def.world
        object.deltaX = 0
        object.deltaY = 0

        table.insert(environment.dynamicObjects, object)
    end
end

function PuzzleObjects.update(level, player, dt, timeline)
    local context = {
        level = level,
        player = player,
        dt = dt,
        timeline = timeline,
        events = {},
    }

    for _, world in ipairs(Timeline.ALL) do
        for _, object in ipairs(level.timelines[world].dynamicObjects) do
            object.deltaX = 0
            object.deltaY = 0
            Types[object.type].update(object, context)
        end
    end

    return context.events
end

return PuzzleObjects
