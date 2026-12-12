local flywheel_recipe = {
    type = "recipe",
    name = "canus-flywheel",

    categories = {
        "crafting-with-fluid",
        "canus-flywheel",
    },

    energy_required = 10,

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
        { type = "item", name = "steel-plate", amount = 30 },
        { type = "item", name = "pipe", amount = 20 },
        { type = "item", name = "refined-concrete", amount = 25 },
        { type = "item", name = "advanced-circuit", amount = 10 },
        { type = "fluid", name = "canus-hydrocarbons", amount = 50 },
    },

    results = {
        { type = "item", name = "canus-flywheel", amount = 1 },
    },
}

data:extend({ flywheel_recipe })

local canus_processes_item_subgroup = {
    type = "item-subgroup",
    name = "canus-processes",

    group = "intermediate-products",
    order = "o[canus]",
}

data:extend({ canus_processes_item_subgroup })
