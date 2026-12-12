local util = require("util")

local technology = {
    type = "technology",
    name = "canus-thruster-productivity",

    icons = util.technology_icon_constant_recipe_productivity("__space-age__/graphics/technology/space-platform-thruster.png"),
    icon_size = 256,

    effects = {
        { type = "change-recipe-productivity", recipe = "thruster-fuel", change = 0.1 },
        { type = "change-recipe-productivity", recipe = "thruster-oxidizer", change = 0.1 },
        { type = "change-recipe-productivity", recipe = "advanced-thruster-fuel", change = 0.1 },
        { type = "change-recipe-productivity", recipe = "advanced-thruster-oxidizer", change = 0.1 },
    },

    prerequisites = {
        "canus-hydrocarbon-science-pack",
    },

    unit = {
        count_formula = "1.5^L*1000",
        ingredients = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 },
            { "canus-hydrocarbon-science-pack", 1 },
        },
        time = 60,
    },

    max_level = "infinite",
    upgrade = true,
}

data:extend({ technology })
