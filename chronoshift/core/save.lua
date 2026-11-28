local Config = require("config.settings")

local Save = {}

local FILE = "save.lua"

local function defaults()
    return {
        settings = {
            master = Config.audio.master,
            sfx = Config.audio.sfx,
            music = Config.audio.music,
            fullscreen = false,
            glitch = true,
        },
        levels = {},
    }
end

local function serialize(value)
    if type(value) == "table" then
        local parts = {}

        for key, item in pairs(value) do
            local name = type(key) == "number" and "[" .. key .. "]" or "[" .. string.format("%q", key) .. "]"
            table.insert(parts, name .. "=" .. serialize(item))
        end

        return "{" .. table.concat(parts, ",") .. "}"
    elseif type(value) == "string" then
        return string.format("%q", value)
    end

    return tostring(value)
end

local function merge(target, source)
    for key, value in pairs(source) do
        if type(value) == "table" and type(target[key]) == "table" then
            merge(target[key], value)
        elseif type(target[key]) == type(value) or type(target[key]) == "nil" then
            target[key] = value
        end
    end
end

Save.data = defaults()

function Save.load()
    Save.data = defaults()

    if not love.filesystem.getInfo(FILE) then
        return
    end

    local chunk = love.filesystem.load(FILE)

    if chunk then
        local ok, saved = pcall(chunk)

        if ok and type(saved) == "table" then
            merge(Save.data, saved)
        end
    end
end

function Save.write()
    love.filesystem.write(FILE, "return " .. serialize(Save.data))
end

function Save.reset()
    Save.data = defaults()
    Save.write()
end

function Save.getLevel(index)
    return Save.data.levels[index]
end

function Save.isUnlocked(index)
    return Config.unlockAllLevels or index == 1 or Save.data.levels[index - 1] ~= nil
end

function Save.firstUnfinished(total)
    for index = 1, total do
        if Save.isUnlocked(index) and not Save.data.levels[index] then
            return index
        end
    end

    return 1
end

function Save.recordLevel(index, time, shards)
    local old = Save.data.levels[index]
    local record = {
        time = time,
        shards = shards,
    }

    if old then
        record.time = math.min(old.time or time, time)
        record.shards = math.max(old.shards or 0, shards)
    end

    Save.data.levels[index] = record
    Save.write()

    return not old or time < old.time, record
end

return Save
