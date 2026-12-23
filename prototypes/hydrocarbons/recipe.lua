local recipe_family = require("prototypes.recipe_family")
local visuals = require("generated.hydrocarbon-visuals")

local family = recipe_family.make_family({
    name = "canus-hydrocarbons",

    icon = visuals.recipe_icon,
    
    order = "e[canus-hydrocarbons]",
    
    energy_required = 2,

    surface_conditions = {
        {
            property = "pressure",
            min = 50,
            max = 50,
        },
    },
    
    ingredients = {
        { type = "fluid", name = "petroleum-gas", amount = 20 },
    },
    results = {
        { type = "fluid", name = "water", amount = 5, unlock = 1},
    }
})

family[2].results = {
    { type = "fluid", name = "canus-hydrocarbons", amount = 15 },
}

data:extend(family )

local hydrocarbons_rocket_fuel_recipe = {
    type = "recipe",
    name = "canus-hydrocarbons-rocket-fuel",

    icons = {
        { icon = data.raw["item"]["rocket-fuel"].icon, icon_size = data.raw["item"]["rocket-fuel"].icon_size },
        { icon = "__canus__/graphics/icons/canus-hydrocarbons-rocket-fuel.png" },
    },

    subgroup = "canus-processes",
    order = "f[canus-hydrocarbons-rocket-fuel]",

    categories = {
        "chemistry",
    },

    energy_required = 10,

    allow_productivity = true,

    ingredients = {
        { type = "fluid", name = "canus-hydrocarbons", amount = 80 },
        { type = "fluid", name = "water", amount = 40 },
    },

    results = {
        { type = "item", name = "rocket-fuel", amount = 1 },
    }
}

data:extend({ hydrocarbons_rocket_fuel_recipe })
