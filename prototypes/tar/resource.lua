local visuals = require("generated.tar-visuals")

local resource = table.deepcopy(data.raw["resource"]["crude-oil"])

resource.name = "canus-tar-vent"

resource.category = "canus-tar"

resource.minable = {
    mining_time = 1,

    required_fluid = "steam",
    fluid_amount = 100, 

    results = {
        { type = "fluid", name = "canus-tar", amount = 10 },
    },
}

resource.autoplace = {
    control = "canus_tar",
    order = "c",
    probability_expression = "canus_tar_probability",
    richness_expression = "canus_tar_richness",
}

resource.icon = visuals.vent_icon
resource.icons = nil
resource.stages = visuals.vent_stages

table.insert(resource.stateless_visualisation, visuals.vent_pool_animation)
for key, value in pairs(visuals.vent_pulse) do resource[key] = value end

resource.draw_stateless_visualisation_under_building = false
resource.collision_box = { { -0.4, -0.4 }, { 0.4, 0.4 } }

resource.map_color = { 0.58, 0.38, 0.78 }

data:extend({ resource })
