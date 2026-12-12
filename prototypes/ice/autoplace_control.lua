local autoplace_control = {
    type = "autoplace-control",
    name = "ice",
    localised_name = { "", "[entity=canus-ice] ", { "entity-name.canus-ice" } },
    
    category = "resource",
    order = "c-z",

    richness = true,
}

data:extend({ autoplace_control })
