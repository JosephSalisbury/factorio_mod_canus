local ice_recipe = {
    type = "recipe",
    name = "canus-ice-freezing",

    enabled = false,

    categories = {
        "chemistry",
        "cryogenics",
    },
    subgroup = "fluid-recipes",
    order = "z[canus]-b[ice-freezing]",

    energy_required = 2,
    
    ingredients = {
        { type = "fluid", name = "water", amount = 80 },
    },
    results = {
        { type = "item", name = "ice", amount = 1 },
    },
}

data:extend({ ice_recipe })

local steam_recipe = {
    type = "recipe",
    name = "canus-water-boiling",

    enabled = false,

    categories = {
        "chemistry",
    },
    subgroup = "fluid-recipes",
    order = "z[canus]-a[steam]",

    energy_required = 1,

    ingredients = {
        { type = "fluid", name = "water", amount = 10 },
    },
    results = {
        { type = "fluid", name = "steam", amount = 10, temperature = 100 },
    },
}

data:extend({ steam_recipe })
