local graphics = require("generated.wellhead-visuals")

local item = table.deepcopy(data.raw["item"]["pumpjack"])

item.name = "canus-wellhead"

item.icon = graphics.icon
item.icon_size = 64

item.place_result = "canus-wellhead"

item.order = "b[fluids]-c[wellhead]"
item.subgroup = "extraction-machine"

data:extend({ item })
