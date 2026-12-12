local graphics = require("generated.wellhead-visuals")

local entity = table.deepcopy(data.raw["mining-drill"]["pumpjack"])

entity.name = "canus-wellhead"

entity.icon = graphics.icon

entity.minable = {
    mining_time = 0.2,
    result = "canus-wellhead",
}

entity.energy_usage = "360kW"
entity.effect_receiver = { base_effect = { productivity = 0.5 } }

entity.mining_speed = 2
entity.resource_categories = {
    "basic-fluid",
    "canus-tar",
}

entity.input_fluid_box = {
    volume = 200,
    pipe_covers = pipecoverspictures(),
    pipe_connections = {
        { direction = defines.direction.west, position = { -1, 0 } },
        { direction = defines.direction.east, position = { 1, 0 } },
    },
}
entity.output_fluid_box.pipe_connections = {
    { direction = defines.direction.north, position = { 0, -1 }, flow_direction = "output" },
    { direction = defines.direction.south, position = { 0, 1 }, flow_direction = "output" },
}

entity.graphics_set = graphics.graphics_set
entity.wet_mining_graphics_set = graphics.graphics_set
entity.drawing_box_vertical_extension = graphics.drawing_box_vertical_extension
entity.circuit_connector = graphics.circuit_connector

data:extend({ entity })
