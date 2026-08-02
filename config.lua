Config = {}

-- Set to true to print extra debug lines (point count, NUI open/close, server
-- confirmations) to the F8 console. Keep false for a clean console in production.
Config.Debug = false

-- Distance (in game units) used by the main loop to decide which points are
-- "worth watching" every frame. It only affects performance, not interaction
-- range: each point still uses its own `radius` to decide when the marker,
-- prompt, and interaction key actually become active.
Config.CullDistance = 15.0

-- Icon keys map to a small built-in SVG set in web/script.js.
-- Available keys: 'wrench', 'info', 'board', 'star'.
--
-- Marker types use the standard GTA V marker type IDs (a few common ones):
--   1  = Vertical cylinder
--   2  = Vertical rings
--   20 = Number/flag style
--   21 = Small chevron ring
--
-- `key` accepts any FiveM keyboard key name (the same names used by
-- RegisterKeyMapping), for example: 'E', 'F', 'G', 'H', 'X', 'SPACE'.
-- Players can rebind the key from the in-game keybind settings under the
-- "FiveM Interaction Kit" category.

Config.Points = {
    {
        name = 'Mechanic Info Point',
        description = 'A quick reference board for the local garage crew. Demonstrates a point with a blip, a marker and an NPC.',
        icon = 'wrench',
        coords = vector3(-347.29, -133.68, 39.01),
        radius = 1.6,
        key = 'E',
        message = 'Press [E] to check the mechanic board',
        blip = {
            sprite = 446,
            color = 5,
            scale = 0.8,
            label = 'Mechanic Info Point',
        },
        marker = {
            type = 1,
            color = { r = 90, g = 140, b = 255, a = 120 },
            scale = { x = 1.0, y = 1.0, z = 0.4 },
        },
        ped = {
            model = 's_m_y_construct_01',
            heading = 250.0,
            scenario = 'WORLD_HUMAN_CLIPBOARD',
            invincible = true,
            freeze = true,
            blockEvents = true,
        },
    },
    {
        name = 'Info Terminal',
        description = 'A standalone info terminal. Demonstrates a point with only a blip and a marker, no NPC required.',
        icon = 'info',
        coords = vector3(-1035.0, -2733.6, 20.2),
        radius = 1.4,
        key = 'E',
        message = 'Press [E] to use the terminal',
        blip = {
            sprite = 511,
            color = 3,
            scale = 0.75,
            label = 'Info Terminal',
        },
        marker = {
            type = 21,
            color = { r = 120, g = 220, b = 200, a = 140 },
            scale = { x = 0.6, y = 0.6, z = 0.6 },
        },
        ped = nil,
    },
    {
        name = 'Community Board',
        description = 'A community notice board with its own interaction key. Demonstrates per-point key configuration.',
        icon = 'board',
        coords = vector3(-269.4, 6316.3, 32.4),
        radius = 1.8,
        key = 'G',
        message = 'Press [G] to read the community board',
        blip = {
            sprite = 501,
            color = 1,
            scale = 0.75,
            label = 'Community Board',
        },
        marker = {
            type = 2,
            color = { r = 250, g = 180, b = 60, a = 120 },
            scale = { x = 0.8, y = 0.8, z = 0.8 },
        },
        ped = {
            model = 'a_m_m_farmer_01',
            heading = 90.0,
            scenario = nil,
            invincible = true,
            freeze = true,
            blockEvents = true,
        },
    },
}
