-- scripts/solar-wind.lua
-- Solar wind on Canus: dust spawned around each player looking at Canus,
-- dense and bright by day, almost gone at night, with gusts, clumps and lift-off from the ice.

local wind = {}

local INTERVAL         = 2        -- run every 2 ticks

-- spawn box around the player, in tiles. Sized for a fully zoomed-out view,
-- and extended upwind by how far a speck travels in its life, so the upwind edge isn't empty.
local HALF_W           = 100
local HALF_H           = 60
local UPWIND           = 36

-- the stream
local DAY_DENSITY      = 0.0015   -- specks per tile per run in full sun
local NIGHT_DENSITY    = 0.0001   -- specks per tile per run in full dark
local PER_EMITTER      = 4        -- specks each stream emitter spawns (matches 4/12 in the data stage)

-- clumps: a few emitters close together, so a denser patch drifts through
local CLUMP_RATE       = 0.35     -- clumps per run in full sun, before gusts
local CLUMP_EMITTERS   = 4
local CLUMP_RADIUS     = 2

-- lift-off: specks rising from sunlit ice
local LIFT_RATE        = 2        -- lift-off attempts per run in full sun (only those landing on ice spawn)
local ICE_TILE         = "canus-ice"

local AREA = (2 * HALF_W + UPWIND) * (2 * HALF_H)

-- 0 in full dark, 1 in full sun, linear across dusk and dawn
local function daylight(surface)
    local t = surface.daytime
    local dusk, evening, morning, dawn = surface.dusk, surface.evening, surface.morning, surface.dawn
    if t <= dusk or t >= dawn then return 1 end
    if t >= evening and t <= morning then return 0 end
    if t < evening then return 1 - (t - dusk) / (evening - dusk) end
    return (t - morning) / (dawn - morning)
end

-- slow, irregular swell between 0.5 and 1.5: two sines at unrelated periods
local function gust(tick)
    return 1 + 0.5 * math.sin(tick / 300) * math.sin(tick / 97 + 1)
end

-- turns a fractional rate into a whole count: 2.3 gives 2, or 3 with 30% chance
local function roll(rate)
    return math.floor(rate) + ((math.random() < rate % 1) and 1 or 0)
end

-- a random point in the spawn box (upwind side extended)
local function in_box(centre)
    return centre.x - HALF_W - UPWIND + math.random() * (2 * HALF_W + UPWIND),
           centre.y + (math.random() * 2 - 1) * HALF_H
end

local function spawn(surface, name, x, y)
    surface.create_entity{ name = name, position = { x, y } }
end

local function emit_for(player, tick)
    local surface = player.surface
    local light = daylight(surface)
    local g = gust(tick)
    local centre = player.position

    -- the stream: more specks and brighter ones by day
    local density = NIGHT_DENSITY + (DAY_DENSITY - NIGHT_DENSITY) * light
    for _ = 1, roll(density * AREA * g / PER_EMITTER) do
        local tier = (math.random() < light) and "bright" or "dim"
        local x, y = in_box(centre)
        spawn(surface, "canus-dust-emitter-" .. tier, x, y)
    end

    -- clumps: denser patches passing through, mostly in gusts
    for _ = 1, roll(CLUMP_RATE * light * g) do
        local cx, cy = in_box(centre)
        for _ = 1, CLUMP_EMITTERS do
            spawn(surface, "canus-dust-emitter-bright",
                cx + (math.random() * 2 - 1) * CLUMP_RADIUS,
                cy + (math.random() * 2 - 1) * CLUMP_RADIUS)
        end
    end

    -- lift-off: sunlit ice sheds specks into the stream
    for _ = 1, roll(LIFT_RATE * light) do
        local x, y = in_box(centre)
        local tile = surface.get_tile(x, y)
        if tile.valid and tile.name == ICE_TILE then
            spawn(surface, "canus-dust-emitter-lift", x, y)
        end
    end
end

function wind.on_nth_tick(event)
    for _, player in pairs(game.connected_players) do
        if player.surface.name == "canus-canus" then
            emit_for(player, event.tick)
        end
    end
end

wind.INTERVAL = INTERVAL
return wind