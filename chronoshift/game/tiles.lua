local Config = require("config.settings")
local Assets = require("core.assets")

local Tiles = {}

Tiles.SIZE = Config.tileSize

Tiles.definitions = {
    medieval = {
        G = { id = "grass", solid = true, color = { 0.32, 0.55, 0.25 } },
        D = { id = "dirt", solid = true, color = { 0.42, 0.30, 0.20 } },
        S = { id = "stone", solid = true, color = { 0.50, 0.50, 0.54 } },
        B = { id = "brick", solid = true, color = { 0.60, 0.30, 0.25 } },
    },
    modern = {
        C = { id = "concrete", solid = true, color = { 0.45, 0.47, 0.52 } },
        A = { id = "asphalt", solid = true, color = { 0.17, 0.18, 0.22 } },
        M = { id = "metal", solid = true, color = { 0.35, 0.45, 0.58 } },
        P = { id = "pavement", solid = true, color = { 0.62, 0.64, 0.68 } },
    },
}

function Tiles.getDefinition(timeline, character)
    local set = Tiles.definitions[timeline]

    return set and set[character]
end

function Tiles.image(timeline, id)
    return Assets.image("assets/tiles/" .. timeline .. "/" .. id .. ".png")
end

return Tiles
