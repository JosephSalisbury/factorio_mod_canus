local technology = {
    type = "technology",
    name = "canus-coal-separation",

    icon = "__base__/graphics/technology/coal-liquefaction.png",
    icon_size = 256,

    effects = {
        { type = "unlock-recipe", recipe = "canus-coal-separation-level-1" },
        { type = "unlock-recipe", recipe = "canus-coal-separation-level-2" },
        { type = "unlock-recipe", recipe = "canus-coal-separation-level-3" },
    },

    prerequisites = {
        "coal-liquefaction",
        "canus-hydrocarbon-science-pack",
    },

    unit = {
        count = 500,
        ingredients = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "canus-hydrocarbon-science-pack", 1 },
        },
        time = 30,
    },
}

data:extend({ technology })
