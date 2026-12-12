local DUST_SHAPES  = { "rise", "sink", "crest", "wave" }
local DUST_COLOURS = {
    white    = { r = 0.95, g = 0.97, b = 1.0 },
    warm     = { r = 1.0,  g = 0.92, b = 0.7 },
    cool     = { r = 0.72, g = 0.86, b = 1.0 },
    grey     = { r = 0.45, g = 0.45, b = 0.47 },
    charcoal = { r = 0.12, g = 0.12, b = 0.13 },
}
local DUST_TIERS = { bright = 0.45, dim = 0.15 }   

local PER_EMITTER = 4
local stream_variants = #DUST_SHAPES * table_size(DUST_COLOURS)

local function dust_smoke(name, sheet, colour, alpha)
    return {
        type = "trivial-smoke",
        name = name,
        animation = {
            filename = "__canus__/graphics/entity/canus/" .. sheet .. ".png",
            width = 64, height = 448,
            frame_count = 40, line_length = 8,
            scale = 0.5,
            animation_speed = 40 / 120,
            priority = "low",
        },
        duration = 120,
        fade_in_duration = 30,
        fade_away_duration = 30,
        start_scale = 1, end_scale = 1,
        color = { r = colour.r, g = colour.g, b = colour.b, a = alpha },
        affected_by_wind = false,
        movement_slow_down_factor = 1,
        cyclic = false,
    }
end

local function smoke_effect(smoke_name, probability, spread)
    return {
        type = "create-trivial-smoke",
        smoke_name = smoke_name,
        probability = probability,
        offset_deviation = { { -spread, -spread }, { spread, spread } },
        initial_height = 1,
        speed = { 0.3, 0 },
        speed_multiplier = 1,
        speed_multiplier_deviation = 0.3,
    }
end

local function emitter(name, effects)
    return {
        type = "explosion",
        name = name,
        hidden = true,
        flags = { "not-on-map" },
        animations = { { filename = "__core__/graphics/empty.png", width = 1, height = 1, frame_count = 1 } },
        created_effect = {
            type = "direct",
            action_delivery = { type = "instant", source_effects = effects },
        },
    }
end

local prototypes = {}

for tier, alpha in pairs(DUST_TIERS) do
    local effects = {}
    for _, shape in pairs(DUST_SHAPES) do
        for colour_name, colour in pairs(DUST_COLOURS) do
            local name = "canus-dust-" .. shape .. "-" .. colour_name .. "-" .. tier
            table.insert(prototypes, dust_smoke(name, "canus-dust-" .. shape, colour, alpha))
            table.insert(effects, smoke_effect(name, PER_EMITTER / stream_variants, 6))
        end
    end
    table.insert(prototypes, emitter("canus-dust-emitter-" .. tier, effects))
end

local lift_effects = {}
for colour_name, colour in pairs(DUST_COLOURS) do
    local name = "canus-dust-lift-" .. colour_name
    table.insert(prototypes, dust_smoke(name, "canus-dust-lift", colour, DUST_TIERS.bright))
    table.insert(lift_effects, smoke_effect(name, 1 / 3, 0.5))
end
table.insert(prototypes, emitter("canus-dust-emitter-lift", lift_effects))

data:extend(prototypes)
