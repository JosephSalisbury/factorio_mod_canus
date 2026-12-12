local technology = {
    type = "technology",
    name = "canus-wellhead",

    icon = "__canus__/graphics/technology/canus-wellhead.png",
    icon_size = 256,

    effects = {
        { type = "unlock-recipe", recipe = "canus-wellhead" },
        { type = "unlock-recipe", recipe = "canus-ice-freezing" },
        { type = "unlock-recipe", recipe = "canus-water-boiling" },
    },

    prerequisites = {
        "canus-planet-discovery-canus",
    },

    research_trigger = {
        type = "mine-entity",
        entities = {
            "canus-rock-huge",
            "canus-rock-big",
        },
    },
}

data:extend({ technology })
