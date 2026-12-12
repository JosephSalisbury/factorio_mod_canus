local recipe = table.deepcopy(data.raw["recipe"]["decider-combinator"])

recipe.name = "canus-latch"

recipe.enabled = false

recipe.results = {
    { type = "item", name = "canus-latch", amount = 1 },
}

data:extend({ recipe })
