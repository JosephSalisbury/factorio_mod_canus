local visuals = require("generated.hydrocarbon-visuals")

local resource = table.deepcopy(data.raw["resource"]["lithium-brine"])

resource.name = "canus-hydrocarbon"

resource.minable = {
    mining_time = 1,

    results = {
        { type = "fluid", name = "canus-hydrocarbons", amount = 10 },
    },
}

resource.autoplace = {
    control = "canus_hydrocarbon",
    order = "b",
    probability_expression = "canus_hydrocarbon_probability",
    richness_expression = "canus_hydrocarbon_richness",
}

resource.icon = visuals.deposit_icon
resource.icons = nil
resource.stages = visuals.deposit_stages
resource.stateless_visualisation = nil
resource.map_color = visuals.map_color

data:extend({ resource })
