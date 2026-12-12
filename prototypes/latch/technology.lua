local technology = {
    type = "technology",
    name = "canus-latch",

    icon = "__canus__/graphics/technology/canus-latch.png",
    icon_size = 256,

    effects = {
        { type = "unlock-recipe", recipe = "canus-latch" },
    },

    prerequisites = {
        "canus-planet-discovery-canus",
        "circuit-network",
    },

    unit = {
        count = 100,
        ingredients = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
        },
        time = 30,
    },

}

data:extend({ technology })
