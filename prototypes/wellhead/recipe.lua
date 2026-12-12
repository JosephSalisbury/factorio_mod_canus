local recipe = {
    type = "recipe",
    name = "canus-wellhead",

    enabled = false,

    categories = {
        "crafting-with-fluid",
        "canus-flywheel",
    },

    energy_required = 5,

    surface_conditions = {
        {
            property = "gravity",
            max = 2
        },
        {
            property = "pressure",
            max = 100,
        },
    },

    ingredients = {
        { type = "item", name = "steel-plate", amount = 15 },
        { type = "item", name = "pipe", amount = 20 },
        { type = "item", name = "concrete", amount = 15 },
        { type = "item", name = "electronic-circuit", amount = 5 },
        { type = "fluid", name = "canus-hydrocarbons", amount = 10 },
    },

    results = {
        { type = "item", name = "canus-wellhead", amount = 1 },
    },
}

data:extend({ recipe })
