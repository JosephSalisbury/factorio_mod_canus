local recipe_family = require("prototypes.recipe_family")

local coal_liquefaction_recipe = data.raw["recipe"]["coal-liquefaction"]

local coal_separation_recipe_family = recipe_family.make_family({
    name = "canus-coal-separation",

    icon = coal_liquefaction_recipe.icon,

    order = "g[canus-coal-separation]",

    energy_required = 2,

    ingredients = coal_liquefaction_recipe.ingredients,
    results = coal_liquefaction_recipe.results,
})

data:extend( coal_separation_recipe_family )
