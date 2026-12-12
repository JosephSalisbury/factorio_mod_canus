local recipe_family = require("prototypes.recipe_family")

local crude_oil_separation_recipe_family = recipe_family.make_family({
    name = "canus-crude-oil-separation",

    icon = "__canus__/graphics/icons/canus-crude-oil-separation.png",
    
    order = "b[canus-crude-oil-separation]",
    
    energy_required = 2,
    
    ingredients = {
        { type = "fluid", name = "crude-oil", amount = 50 },
    },

    results = {
        { type = "fluid", name = "water", amount = 10, unlock = 1 },
        { type = "fluid", name = "heavy-oil", amount = 15, unlock = 1 },
        { type = "fluid", name = "light-oil", amount = 20, unlock = 2 },
        { type = "fluid", name = "petroleum-gas", amount = 25, unlock = 3 },
    },
})

data:extend(crude_oil_separation_recipe_family )

local heavy_oil_separation_recipe_family = recipe_family.make_family({
    name = "canus-heavy-oil-separation",

    icon = "__canus__/graphics/icons/canus-heavy-oil-separation.png",

    order = "c[canus-heavy-oil-separation]",

    energy_required = 2,

    ingredients = {
        { type = "fluid", name = "heavy-oil", amount = 50 },
    },

    results = {
        { type = "fluid", name = "light-oil", amount = 30, unlock = 1 },
        { type = "fluid", name = "petroleum-gas", amount = 20, unlock = 2 },
    },
})

data:extend(heavy_oil_separation_recipe_family )

local light_oil_separation_recipe_family = recipe_family.make_family({
    name = "canus-light-oil-separation",

    icon = "__canus__/graphics/icons/canus-light-oil-separation.png",

    order = "d[canus-light-oil-separation]",

    energy_required = 2,

    ingredients = {
        { type = "fluid", name = "light-oil", amount = 30 },
    },

    results = {
        { type = "fluid", name = "petroleum-gas", amount = 20, unlock = 1 },
    },
})

data:extend(light_oil_separation_recipe_family )
