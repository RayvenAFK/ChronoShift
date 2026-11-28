local Config = require("config.settings")

local Timeline = {}

Timeline.PAST = "medieval"
Timeline.FUTURE = "modern"
Timeline.ALL = { Timeline.PAST, Timeline.FUTURE }

function Timeline.switch(current)
    if current == Timeline.PAST then
        return Timeline.FUTURE
    end

    return Timeline.PAST
end

function Timeline.getName(timeline)
    return Config.worlds[timeline].name
end

function Timeline.getTheme(timeline)
    return Config.worlds[timeline]
end

return Timeline
