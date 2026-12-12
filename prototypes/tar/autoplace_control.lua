local autoplace_control = {
    type = "autoplace-control",
    name = "canus_tar",
    localised_name = { "", "[entity=canus-tar-vent] ", { "entity-name.canus-tar-vent" } },

    category = "resource",
    order = "b-z",

    richness = true,
}

data:extend({ autoplace_control })
