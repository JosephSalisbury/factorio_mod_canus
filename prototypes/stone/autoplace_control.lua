local autoplace_control = {
    type = "autoplace-control",
    name = "stone",
    localised_name = { "", "[entity=stone] ", { "entity-name.stone" } },

    category = "resource",
    order = "c-z",

    richness = true
}

data:extend({ autoplace_control })
