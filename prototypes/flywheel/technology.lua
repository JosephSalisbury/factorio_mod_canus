local technology = {
    type = "technology",
    name = "canus-flywheel",

    icon = "__canus__/graphics/technology/canus-flywheel.png",
    icon_size = 256,

    effects = {
        { type = "unlock-recipe", recipe = "canus-flywheel" },

        { type = "unlock-recipe", recipe = "canus-tar-processing-level-1" },
        { type = "unlock-recipe", recipe = "canus-tar-processing-level-2" },
        { type = "unlock-recipe", recipe = "canus-tar-processing-level-3" },

        { type = "unlock-recipe", recipe = "canus-crude-oil-separation-level-1" },
        { type = "unlock-recipe", recipe = "canus-crude-oil-separation-level-2" },
        { type = "unlock-recipe", recipe = "canus-crude-oil-separation-level-3" },

        { type = "unlock-recipe", recipe = "canus-heavy-oil-separation-level-1" },
        { type = "unlock-recipe", recipe = "canus-heavy-oil-separation-level-2" },
        { type = "unlock-recipe", recipe = "canus-heavy-oil-separation-level-3" },

        { type = "unlock-recipe", recipe = "canus-light-oil-separation-level-1" },
        { type = "unlock-recipe", recipe = "canus-light-oil-separation-level-2" },
        { type = "unlock-recipe", recipe = "canus-light-oil-separation-level-3" },

        { type = "unlock-recipe", recipe = "canus-hydrocarbons-level-1" },
        { type = "unlock-recipe", recipe = "canus-hydrocarbons-level-2" },
        { type = "unlock-recipe", recipe = "canus-hydrocarbons-level-3" },
    },

    prerequisites = {
        "canus-wellhead",
    },

    research_trigger = {
        type = "mine-entity",
        entities = {
            "canus-hydrocarbon",
        },
    },
}

data:extend({ technology })
