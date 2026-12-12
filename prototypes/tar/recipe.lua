local recipe_family = require("prototypes.recipe_family")
local visuals = require("generated.tar-visuals")

local family = recipe_family.make_family({
    name = "canus-tar-processing",

    icon = visuals.processing_icon,

    order = "a[canus-tar-processing]",

    energy_required = 2,

    ingredients = {
        { type = "fluid", name = "canus-tar", amount = 20 },
        { type = "fluid", name = "water", amount = 10 },
    },
    results = {
        { type = "fluid", name = "crude-oil", amount = 10, unlock = 1 },
        { type = "item", name = "ice", amount = 1, independent_probability = 0.3, unlock = 1 },
        { type = "item", name = "carbon", amount = 1, independent_probability = 0.1, unlock = 1 },
        { type = "item", name = "stone", amount = 1, independent_probability = 0.05, unlock = 1 },
    }
})

data:extend(family )
