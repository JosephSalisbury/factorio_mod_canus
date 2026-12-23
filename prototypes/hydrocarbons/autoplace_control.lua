local autoplace_control = {
    type = "autoplace-control",
    name = "canus_hydrocarbon",
    localised_name = { "", "[entity=canus-hydrocarbon] ", { "entity-name.canus-hydrocarbon" } },

    category = "resource",
    order = "b-z",

    richness = true,
}

data:extend({ autoplace_control })
