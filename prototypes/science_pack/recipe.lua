local recipe_family = require("prototypes.recipe_family")

local family = recipe_family.make_family({
    name = "canus-hydrocarbon-science-pack",

    icon = "__canus__/graphics/icons/canus-hydrocarbon-science-pack.png",
    icons = nil,

    subgroup = "science-pack",
    order = "j[canus-hydrocarbon-science-pack]",
    
    min_level = 3,
    
    energy_required = 4,

    surface_conditions = {
        {
            property = "pressure",
            min = 50,
            max = 50,
        },
    },
    
    ingredients = {
        { type = "fluid", name = "canus-hydrocarbons", amount = 25 },
        { type = "item", name = "ice", amount = 20 },
        { type = "item", name = "stone", amount = 10},
    },
    results = {
        { type = "item", name = "canus-hydrocarbon-science-pack", amount = 1, unlock = 3 },
    }
})

data:extend(family )
