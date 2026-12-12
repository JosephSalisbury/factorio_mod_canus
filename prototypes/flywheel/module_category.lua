local module_category = {
    type = "module-category",
    name = "canus-flywheel-level",
}

data:extend({ module_category })

local flywheel_level_1_module = {
    type = "module",
    name = "canus-flywheel-level-1",

    icon = "__base__/graphics/icons/speed-module.png",

    category = "canus-flywheel-level",

    tier = 1,
    stack_size = 1,

    hidden = true,

    effect = {
        consumption = 0,
        speed = -0.2,
    },
}

data:extend({ flywheel_level_1_module })

local flywheel_level_2_module = {
    type = "module",
    name = "canus-flywheel-level-2",

    icon = "__base__/graphics/icons/speed-module.png",

    category = "canus-flywheel-level",

    tier = 1,
    stack_size = 1,

    hidden = true,

    effect = {
        consumption = 0.8,
        speed = 0.4,
    },
}

data:extend({ flywheel_level_2_module })

local flywheel_level_3_module = {
    type = "module",
    name = "canus-flywheel-level-3",

    icon = "__base__/graphics/icons/speed-module.png",

    category = "canus-flywheel-level",

    tier = 1,
    stack_size = 1,

    hidden = true,

    effect = {
        consumption = 2.0,
        speed = 1.4,
    },
}

data:extend({ flywheel_level_3_module })
