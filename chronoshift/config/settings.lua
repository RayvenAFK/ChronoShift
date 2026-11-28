local Settings = {}

Settings.title = "CHRONO//SHIFT"
Settings.version = "v0.1"

Settings.screen = { width = 960, height = 540 }
Settings.tileSize = 32

Settings.unlockAllLevels = false
Settings.ghostOtherWorld = true
Settings.showGrid = false

Settings.keys = {
    left = { "a", "left" },
    right = { "d", "right" },
    jump = { "space", "w", "up" },
    shift = { "q", "e" },
    restart = { "r" },
    pause = { "escape", "p" },

    up = { "up", "w" },
    down = { "down", "s" },
    menuLeft = { "left", "a" },
    menuRight = { "right", "d" },
    confirm = { "return", "kpenter", "space" },
    back = { "escape", "backspace" },
    fullscreen = { "f11" },
}

Settings.player = {
    width = 32,
    height = 32,
    speed = 240,
    jumpForce = -560,
    gravity = 1400,
    maxFall = 900,
    coyoteTime = 0.08,
    jumpBuffer = 0.10,
    jumpCut = 0.5,
}

Settings.camera = { smoothness = 8 }

Settings.shift = { effectTime = 0.4 }

Settings.glitch = { interval = 0.85, duration = 0.30 }

Settings.hud = { hintTime = 7, messageTime = 2 }

Settings.worlds = {
    medieval = {
        name = "MEDIEVAL ERA",
        accent = { 0.95, 0.72, 0.43 },
        background = { 0.12, 0.09, 0.08 },
        platform = { 0.48, 0.37, 0.28 },
        platformEdge = { 0.72, 0.55, 0.37 },
        parallax = { sky = 0.05, distant = 0.20, foreground = 0.45 },
    },
    modern = {
        name = "MODERN CITY",
        accent = { 0.35, 0.80, 1.00 },
        background = { 0.035, 0.045, 0.10 },
        platform = { 0.28, 0.34, 0.43 },
        platformEdge = { 0.30, 0.75, 0.95 },
        parallax = { sky = 0.05, distant = 0.20, foreground = 0.45 },
    },
}

Settings.colors = {
    spike = { 1.0, 0.2, 0.2 },
    shard = { 1.0, 0.85, 0.35 },
    exit = { 0.3, 0.8, 1.0 },
    elevator = { 0.25, 0.75, 0.95 },
    mover = { 0.85, 0.45, 1.0 },
    button = { 1.0, 0.55, 0.25 },
    door = { 0.9, 0.3, 0.55 },
}

Settings.ui = {
    fontPath = "assets/fonts/ui.ttf",
    fadeTime = 0.22,
    creditsSpeed = 38,
    menuBackground = "assets/ui/backgrounds/main_menu.png",
    colors = {
        panel = { 0.04, 0.05, 0.11, 0.80 },
        panelHover = { 0.10, 0.16, 0.30, 0.92 },
        panelLocked = { 0.08, 0.08, 0.12, 0.80 },
        border = { 0.35, 0.80, 1.00 },
        accent = { 0.35, 0.80, 1.00 },
        accent2 = { 1.00, 0.35, 0.85 },
        text = { 1, 1, 1 },
        textDim = { 0.62, 0.68, 0.82 },
        good = { 0.35, 1.0, 0.65 },
        overlay = { 0, 0, 0, 0.65 },
    },
}

Settings.audio = { master = 0.8, sfx = 0.8, music = 0.5 }

Settings.text = {
    play = "PLAY",
    levelSelect = "LEVEL SELECT",
    settings = "SETTINGS",
    credits = "CREDITS",
    quit = "QUIT",
    back = "BACK",
    resume = "RESUME",
    restart = "RESTART",
    mainMenu = "MAIN MENU",
    nextLevel = "NEXT LEVEL",
    replay = "REPLAY",
    levelComplete = "LEVEL COMPLETE",
    paused = "PAUSED",
    locked = "LOCKED",
    shiftBlocked = "Cannot shift here!",
    respawn = "You were returned to the starting point.",
    controls = "A/D Move   SPACE Jump   Q Shift   R Restart   ESC Pause",
}

Settings.credits = {
    { heading = "CHRONO//SHIFT", lines = { "Shift through two different eras to solve puzzles!" } },
    { heading = "BY", lines = { "FaultedRay" } },
    { heading = "ART", lines = { "Character Sprites by FaultedRay", "City background layers by PixelFranek", "Medieval background layers by shackal", "Cloud background layers from ITCH.IO Free Game Assets" } },
    { heading = "MUSIC & SOUND", lines = { "Helton Yan's Old School Shonen Music Pack", "Sci-Fi Music Pack Vol. 2 by alkakrab" , "Shapeforms' Audio Free Sound Effects."} },
    { heading = "FONT", lines = { "DejaVu Sans Mono" } },
    { heading = "BUILT WITH", lines = { "LÖVE 11.5" } },
    { heading = "THANK YOU FOR PLAYING", lines = {} },
}

return Settings
