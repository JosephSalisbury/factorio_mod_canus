local resource = table.deepcopy(data.raw["resource"]["calcite"])

resource.name = "ice"

resource.icon = data.raw["item"]["ice"].icon
resource.icons = nil

resource.minable = {
    mining_time = 0.5,

    mining_particle = resource.minable.mining_particle,

    result = "ice",
}

resource.autoplace = {
    control = "ice",
    order = "c-a",
    probability_expression = "canus_ice_probability",
    richness_expression = "canus_ice_richness",
}

resource.map_color = { 0.35, 0.75, 1.0 }
resource.mining_visualisation_tint = { 0.75, 0.9, 1.0 }
resource.stages.sheet.tint = { 0.75, 0.9, 1.0 }

resource.factoriopedia_simulation = nil

data:extend({ resource })
