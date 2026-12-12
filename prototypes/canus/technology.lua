local technology = table.deepcopy(data.raw["technology"]["planet-discovery-vulcanus"])

technology.name = "canus-planet-discovery-canus"

technology.icons = util.technology_icon_constant_planet("__canus__/graphics/technology/canus.png")
technology.icon_size = 256

technology.prerequisites = {
    "space-platform-thruster",
    "recycling",
    "heating-tower",
}

technology.effects = {
    {
        type = "unlock-space-location",
        space_location = "canus-canus",
        use_icon_overlay_constant = true,
    },
    {
        type = "unlock-recipe",
        recipe = "canus-hydrocarbons-rocket-fuel"
    },
}

technology.unit = {
    count = 2000,
    ingredients = {
        { "automation-science-pack", 1 },
        { "logistic-science-pack", 1 },
        { "chemical-science-pack", 1 },
        { "production-science-pack", 1 },
        { "utility-science-pack", 1 },
        { "space-science-pack", 1 },
    },
    time = 60,
}

data:extend({ technology })
