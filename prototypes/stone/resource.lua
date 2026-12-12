local resource = table.deepcopy(data.raw["resource"]["stone"])

resource.name = "stone"

resource.autoplace = {
    control = "stone",
    order = "c-b",
    probability_expression = "canus_stone_probability",
    richness_expression = "canus_stone_richness",
}

data:extend({ resource })
