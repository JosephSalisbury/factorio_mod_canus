local item = table.deepcopy(data.raw["item"]["space-science-pack"])

item.name = "canus-hydrocarbon-science-pack"

item.subgroup = "science-pack"
item.order = "j[canus-hydrocarbon-science-pack]"

item.icon = "__canus__/graphics/icons/canus-hydrocarbon-science-pack.png"
item.icons = nil

data:extend({ item })
