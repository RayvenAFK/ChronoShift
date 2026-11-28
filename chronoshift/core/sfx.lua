local Save = require("core.save")

local Sfx = {
    sounds = {},
    music = nil,
    musicName = nil,
}

local RATE = 22050
local EXTENSIONS = { "ogg", "wav", "mp3" }

Sfx.definitions = {
    hover = { notes = { { 660, 0.03 } }, wave = "square", volume = 0.12 },
    click = { notes = { { 520, 0.04 }, { 780, 0.05 } }, wave = "square", volume = 0.2 },
    jump = { sweep = { 260, 520 }, duration = 0.5, wave = "square", volume = 0.18 },
    shift = { sweep = { 180, 1100 }, duration = 0.28, wave = "saw", volume = 0.22 },
    deny = { sweep = { 200, 110 }, duration = 0.18, wave = "square", volume = 0.2 },
    death = { sweep = { 420, 60 }, duration = 0.4, wave = "noise", volume = 0.25 },
    shard = { notes = { { 880, 0.06 }, { 1320, 0.1 } }, wave = "triangle", volume = 0.25 },
    button = { notes = { { 330, 0.06 }, { 495, 0.12 } }, wave = "square", volume = 0.2 },
    complete = {
        notes = { { 523, 0.12 }, { 659, 0.12 }, { 784, 0.12 }, { 1047, 0.3 } },
        wave = "square",
        volume = 0.22,
    },
}

local function waveform(kind, phase)
    if kind == "square" then
        return phase < 0.5 and 1 or -1
    elseif kind == "saw" then
        return phase * 2 - 1
    elseif kind == "triangle" then
        return 4 * math.abs(phase - 0.5) - 1
    elseif kind == "noise" then
        return love.math.random() * 2 - 1
    end

    return math.sin(phase * math.pi * 2)
end

local function synthesize(definition)
    local segments = definition.notes

    if not segments then
        segments = { { definition.sweep, definition.duration } }
    end

    local total = 0

    for _, segment in ipairs(segments) do
        total = total + math.floor(segment[2] * RATE)
    end

    local data = love.sound.newSoundData(total, RATE, 16, 1)
    local index = 0
    local phase = 0

    for _, segment in ipairs(segments) do
        local from, to = segment[1], segment[1]

        if type(segment[1]) == "table" then
            from, to = segment[1][1], segment[1][2]
        end

        local count = math.floor(segment[2] * RATE)

        for i = 0, count - 1 do
            local t = i / count
            local frequency = from + (to - from) * t
            phase = (phase + frequency / RATE) % 1

            local envelope = math.min(1, i / 60) * (1 - t)
            data:setSample(index, waveform(definition.wave, phase) * envelope * definition.volume)
            index = index + 1
        end
    end

    return data
end

local function findFile(name)
    for _, extension in ipairs(EXTENSIONS) do
        local path = "assets/audio/" .. name .. "." .. extension

        if love.filesystem.getInfo(path) then
            return path
        end
    end

    return nil
end

function Sfx.load()
    for name, definition in pairs(Sfx.definitions) do
        local path = findFile(name)

        if path then
            Sfx.sounds[name] = love.audio.newSource(path, "static")
        else
            local ok, data = pcall(synthesize, definition)

            if ok then
                Sfx.sounds[name] = love.audio.newSource(data)
            end
        end
    end
end

function Sfx.play(name)
    local source = Sfx.sounds[name]

    if not source then
        return
    end

    source = source:clone()
    source:setVolume(Save.data.settings.sfx)
    source:play()
end

function Sfx.playMusic(name)
    if Sfx.musicName == name then
        return
    end

    if Sfx.music then
        Sfx.music:stop()
        Sfx.music = nil
    end

    Sfx.musicName = name

    local path = findFile("music_" .. name)

    if path then
        Sfx.music = love.audio.newSource(path, "stream")
        Sfx.music:setLooping(true)
        Sfx.applyVolumes()
        Sfx.music:play()
    end
end

function Sfx.applyVolumes()
    local settings = Save.data.settings

    love.audio.setVolume(settings.master)

    if Sfx.music then
        Sfx.music:setVolume(settings.music)
    end
end

return Sfx
