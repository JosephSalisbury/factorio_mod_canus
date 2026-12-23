local autoplace_control = {
    type = "autoplace-control",
    name = "canus_stone",
    localised_name = { "", "[entity=stone] ", { "entity-name.stone" } },

    category = "resource",
    order = "c-z",

    richness = true,
}

data:extend({ autoplace_control })
