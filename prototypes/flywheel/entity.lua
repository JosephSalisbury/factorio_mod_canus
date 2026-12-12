local graphics = require("graphics")
local util = require("util")

local cc_entity = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"])

cc_entity.name = "canus-flywheel-constant-combinator"

cc_entity.flags = {
    "not-on-map",
    "hide-alt-info",
    "not-blueprintable",
    "not-deconstructable",
    "placeable-off-grid",
}

cc_entity.hidden = true
cc_entity.minable = nil
cc_entity.collision_mask = { layers = {} }
cc_entity.selectable_in_game = false

cc_entity.sprites = util.empty_sprite()
cc_entity.activity_led_light = nil
cc_entity.activity_led_sprites = util.empty_sprite()

data:extend({ cc_entity })

local beacon_entity = table.deepcopy(data.raw["beacon"]["beacon"])

beacon_entity.name = "canus-flywheel-beacon"

beacon_entity.flags = {
    "not-on-map",
    "hide-alt-info",
    "not-blueprintable",
    "not-deconstructable",
    "placeable-off-grid",
}

beacon_entity.hidden = true
beacon_entity.minable = nil
beacon_entity.collision_mask = { layers = {} }
beacon_entity.collision_box = { { -0.2, -0.2 }, { 0.2, 0.2 } }
beacon_entity.selection_box = { { -0.2, -0.2 }, { 0.2, 0.2 } }
beacon_entity.selectable_in_game = false

beacon_entity.graphics_set = nil
beacon_entity.radius_visualisation_picture = nil
beacon_entity.water_reflection = nil
beacon_entity.working_sound = nil
beacon_entity.corpse = nil
beacon_entity.dying_explosion = nil
beacon_entity.fast_replaceable_group = nil

beacon_entity.supply_area_distance = 0
beacon_entity.energy_source = { type = "void" }

beacon_entity.module_slots = 1
beacon_entity.allowed_module_categories = { "canus-flywheel-level" }
beacon_entity.allowed_effects = {
    "consumption",
    "speed",
}
beacon_entity.distribution_effectivity = 1
beacon_entity.profile = { 1 }

data:extend({ beacon_entity })

local entity = table.deepcopy(data.raw["assembling-machine"]["oil-refinery"])

entity.name = "canus-flywheel"

entity.minable = {
    mining_time = 0.2,
    result = "canus-flywheel"
}

entity.energy_usage = "1800kW"
entity.effect_receiver = { base_effect = { productivity = 0.5 } }

entity.module_slots = 2
entity.allowed_effects = {
    "consumption",
    "speed",
}

entity.crafting_categories = {
    "canus-flywheel",
}

entity.fluid_boxes = {
    {
        production_type = "input",
        volume = 500,
        pipe_covers = data.raw["assembling-machine"]["oil-refinery"].fluid_boxes[1].pipe_covers,
        pipe_connections = {
            { flow_direction = "input", direction = defines.direction.north, position = { -0.5, -1.5 } },
        },
    },
    {
        production_type = "input",
        volume = 500,
        pipe_covers = data.raw["assembling-machine"]["oil-refinery"].fluid_boxes[1].pipe_covers,
        pipe_connections = {
            { flow_direction = "input", direction = defines.direction.south, position = { 0.5, 1.5 } },
        },
    },
    {
        production_type = "output",
        volume = 250,
        pipe_covers = data.raw["assembling-machine"]["oil-refinery"].fluid_boxes[1].pipe_covers,
        pipe_connections = {
            { flow_direction = "output", direction = defines.direction.west, position = { -1.5, -1.5 } },
        },
    },
    {
        production_type = "output",
        volume = 250,
        pipe_covers = data.raw["assembling-machine"]["oil-refinery"].fluid_boxes[1].pipe_covers,
        pipe_connections = {
            { flow_direction = "output", direction = defines.direction.east, position = { 1.5, 1.5 } },
        },
    },
    {
        production_type = "output",
        volume = 250,
        pipe_covers = data.raw["assembling-machine"]["oil-refinery"].fluid_boxes[1].pipe_covers,
        pipe_connections = {
            { flow_direction = "output", direction = defines.direction.west, position = { -1.5, 1.5 } },
        },
    },
    {
        production_type = "output",
        volume = 250,
        pipe_covers = data.raw["assembling-machine"]["oil-refinery"].fluid_boxes[1].pipe_covers,
        pipe_connections = {
            { flow_direction = "output", direction = defines.direction.east, position = { 1.5, -1.5 } },
        },
    },
}

entity.collision_box = {{-1.9, -1.9}, {1.9, 1.9}}
entity.selection_box = {{-2, -2}, {2, 2}}

graphics.apply(entity)
data:extend(graphics.prototypes)

data:extend({ entity })
