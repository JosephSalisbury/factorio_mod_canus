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
            property = "pressure",
            min = 50,
            max = 50,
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
