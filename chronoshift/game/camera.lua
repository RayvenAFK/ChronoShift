local Config = require("config.settings")

local Camera = {}

local function target(player, level, screenW, screenH)
    local x = player.x + player.w / 2 - screenW / 2
    local y = player.y + player.h / 2 - screenH / 2

    x = math.max(0, math.min(x, level.width - screenW))
    y = math.max(0, math.min(y, level.height - screenH))

    return x, y
end

function Camera.new()
    return { x = 0, y = 0 }
end

function Camera.snap(camera, player, level, screenW, screenH)
    camera.x, camera.y = target(player, level, screenW, screenH)
end

function Camera.update(camera, player, level, screenW, screenH, dt)
    local targetX, targetY = target(player, level, screenW, screenH)
    local amount = 1 - math.exp(-Config.camera.smoothness * dt)

    camera.x = camera.x + (targetX - camera.x) * amount
    camera.y = camera.y + (targetY - camera.y) * amount
end

return Camera
