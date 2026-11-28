local Tiles = require("game.tiles")
local Timeline = require("game.timeline")
local PuzzleObjects = require("game.puzzle_objects")

local LevelLoader = {}

local list = require("config.levels")

function LevelLoader.count()
    return #list
end

function LevelLoader.data(index)
    return require(list[index])
end

local function newEnvironment()
    return {
        platforms = {},
        tiles = {},
        dynamicObjects = {},
        spikes = {},
        shards = {},
        exit = nil,
    }
end

local function addSolidRun(environment, row, firstColumn, lastColumn, ts)
    table.insert(environment.platforms, {
        x = (firstColumn - 1) * ts,
        y = (row - 1) * ts,
        w = (lastColumn - firstColumn + 1) * ts,
        h = ts,
        solid = true,
    })
end

local function parseWorld(level, world, rows, ts)
    local environment = level.timelines[world]

    for rowIndex, line in ipairs(rows) do
        local runStart = nil

        for column = 1, #line + 1 do
            local character = column <= #line and line:sub(column, column) or "."
            local definition = Tiles.getDefinition(world, character)
            local x = (column - 1) * ts
            local y = (rowIndex - 1) * ts

            if definition then
                table.insert(environment.tiles, {
                    x = x,
                    y = y,
                    w = ts,
                    h = ts,
                    id = definition.id,
                    color = definition.color,
                })
            elseif character == "^" or character == "v" then
                local flipped = character == "v"

                table.insert(environment.spikes, {
                    x = x + 6,
                    y = flipped and y or y + 14,
                    w = ts - 12,
                    h = ts - 14,
                    cellX = x,
                    cellY = y,
                    flipped = flipped,
                })
            elseif character == "*" then
                table.insert(environment.shards, {
                    x = x + 8,
                    y = y + 8,
                    w = ts - 16,
                    h = ts - 16,
                    collected = false,
                })
            elseif character == "E" then
                environment.exit = {
                    x = x + 4,
                    y = y - ts,
                    w = ts - 8,
                    h = ts * 2,
                }
            elseif character == "@" then
                if not level.playerStart then
                    level.playerStart = { x = x, y = y }
                end
            elseif character ~= "." and character ~= " " then
                error(string.format(
                    "Level '%s': unknown character '%s' in %s world, row %d, column %d",
                    level.name, character, world, rowIndex, column
                ))
            end

            if definition and definition.solid then
                runStart = runStart or column
            elseif runStart then
                addSolidRun(environment, rowIndex, runStart, column - 1, ts)
                runStart = nil
            end
        end
    end
end

function LevelLoader.build(data)
    local ts = Tiles.SIZE
    local level = {
        name = data.name,
        hint = data.hint,
        startWorld = data.startWorld or Timeline.PAST,
        flags = {},
        timelines = {},
        shardTotal = 0,
        width = 0,
        height = 0,
    }

    for _, world in ipairs(Timeline.ALL) do
        local rows = data[world]

        if not rows then
            error("Level '" .. tostring(data.name) .. "' is missing the '" .. world .. "' map")
        end

        level.timelines[world] = newEnvironment()
        level.height = math.max(level.height, #rows * ts)

        for _, line in ipairs(rows) do
            level.width = math.max(level.width, #line * ts)
        end
    end

    for _, world in ipairs(Timeline.ALL) do
        parseWorld(level, world, data[world], ts)
        level.shardTotal = level.shardTotal + #level.timelines[world].shards
    end

    if not level.playerStart then
        error("Level '" .. tostring(data.name) .. "' has no '@' player start")
    end

    PuzzleObjects.build(level, data.objects, ts)

    return level
end

function LevelLoader.load(index)
    return LevelLoader.build(LevelLoader.data(index))
end

return LevelLoader
