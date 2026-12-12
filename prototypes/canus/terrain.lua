local canus_terrain = require("__canus__.generated.canus-terrain")

local roles = { rock = "canus-rock", ice = "canus-ice", ice_outcrop = "canus-ice-outcrop", tar_ice = "canus-tar-ice" }
for role, name in pairs(roles) do
    local tile = data.raw.tile[name]
    if tile then
        tile.variants = canus_terrain.tile_variants(role)
        tile.map_color = canus_terrain.tile_map_color(role)
        tile.layer = canus_terrain.tile_layer[role]
        tile.autoplace = { probability_expression = canus_terrain.tile_autoplace[role] }
    end
end

data:extend(canus_terrain.prototypes())

local rock = data.raw.tile["canus-rock"]
rock.collision_mask = rock.collision_mask or { layers = {} }
rock.collision_mask.layers.canus_highland = true

local mgs = data.raw.planet["canus-canus"].map_gen_settings
mgs.cliff_settings = mgs.cliff_settings or {}
mgs.cliff_settings.name = "cliff-canus"

mgs.autoplace_settings = mgs.autoplace_settings or {}
for _, kind in pairs({ "tile", "decorative", "entity" }) do
    mgs.autoplace_settings[kind] = mgs.autoplace_settings[kind] or { settings = {} }
end
for _, name in pairs(roles) do
    mgs.autoplace_settings.tile.settings[name] = {}
end
for _, name in pairs(canus_terrain.decorative_names) do
    mgs.autoplace_settings.decorative.settings[name] = {}
end
for _, name in pairs(canus_terrain.entity_names) do
    mgs.autoplace_settings.entity.settings[name] = {}
end
