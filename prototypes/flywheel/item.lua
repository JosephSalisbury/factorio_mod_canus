local graphics = require("graphics")

local item = table.deepcopy(data.raw["item"]["oil-refinery"])

item.name = "canus-flywheel"

item.icon = graphics.icon
item.icon_size = 64

item.place_result = "canus-flywheel"

item.order = "g[electromagnetic-plant]-z[flywheel]"
item.subgroup = "production-machine"

data:extend({ item })
