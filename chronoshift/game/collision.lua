local Collision = {}

function Collision.overlaps(a, b)
    return a.x < b.x + b.w
       and a.x + a.w > b.x
       and a.y < b.y + b.h
       and a.y + a.h > b.y
end

function Collision.getSolids(level, timeline)
    local solids = {}
    local environment = level.timelines[timeline]

    if not environment then
        return solids
    end

    for _, platform in ipairs(environment.platforms) do
        table.insert(solids, platform)
    end

    for _, object in ipairs(environment.dynamicObjects) do
        if object.solid and not object.destroyed then
            table.insert(solids, object)
        end
    end

    return solids
end

return Collision
