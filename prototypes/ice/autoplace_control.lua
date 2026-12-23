local autoplace_control = {
    type = "autoplace-control",
    name = "ice",
    localised_name = { "", "[entity=ice] ", { "entity-name.ice" } },
    
    category = "resource",
    order = "c-z",

    richness = true,
}

data:extend({ autoplace_control })
