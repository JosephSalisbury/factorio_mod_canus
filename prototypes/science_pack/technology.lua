local technology = {
    type = "technology",
    name = "canus-hydrocarbon-science-pack",

    icon = "__canus__/graphics/technology/canus-hydrocarbon-science-pack.png",
    icon_size = 256,

    essential = true,

    effects = {
        { type = "unlock-recipe", recipe = "canus-hydrocarbon-science-pack-level-3" },
    },

    prerequisites = {
        "canus-flywheel",
    },

    research_trigger = {
        type = "craft-fluid",
        fluid = "canus-hydrocarbons",
        amount = 1000,
    },
}

data:extend({ technology })
