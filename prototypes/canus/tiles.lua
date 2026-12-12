local ice_tile = table.deepcopy(data.raw["tile"]["snow-flat"])

ice_tile.name = "canus-ice"

ice_tile.walking_speed_modifier = 0.9

ice_tile.autoplace = {
    probability_expression = "max(max(canus_biome_fields_ice, canus_biome_craters_ice), max(canus_biome_outcroppings_ice, canus_biome_outcroppings_oil))",
}

data:extend({ ice_tile })

local ice_outcrop_tile = table.deepcopy(data.raw["tile"]["snow-flat"])

ice_outcrop_tile.name = "canus-ice-outcrop"

ice_outcrop_tile.walking_speed_modifier = 0.8

ice_outcrop_tile.autoplace = {
    probability_expression = "max(max(canus_biome_fields_ice, canus_biome_craters_ice), max(canus_biome_outcroppings_ice, canus_biome_outcroppings_oil))",
}

data:extend({ ice_outcrop_tile })

local ice_tar_tile = table.deepcopy(data.raw["tile"]["snow-flat"])

ice_tar_tile.name = "canus-tar-ice"

ice_tar_tile.walking_speed_modifier = 0.8

ice_tar_tile.autoplace = {
    probability_expression = "max(max(canus_biome_fields_ice, canus_biome_craters_ice), max(canus_biome_outcroppings_ice, canus_biome_outcroppings_oil))",
}

data:extend({ ice_tar_tile })

local rock_tile = table.deepcopy(data.raw["tile"]["volcanic-soil-dark"])

rock_tile.name = "canus-rock"

rock_tile.autoplace = {
    probability_expression = "max(canus_biome_outcroppings_rock, max(canus_biome_fields_rock, canus_biome_craters_rock))",
}

data:extend({ rock_tile })

local collision_layer = {
    type = "collision-layer",
    name = "canus_lowland",
}

data:extend({ collision_layer })

local LOWLAND_TILES = {
    "canus-ice",
    "canus-ice-outcrop",
    "canus-tar-ice",

}

for _, name in pairs(LOWLAND_TILES) do
    local tile = data.raw["tile"][name]
    tile.collision_mask = {
        layers = {
            ground_tile = true,
            canus_lowland = true,
        },
    }
end
