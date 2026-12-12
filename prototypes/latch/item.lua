local item = table.deepcopy(data.raw["item"]["decider-combinator"])

item.name = "canus-latch"

item.icon = require("generated.latch-graphics").icon

item.place_result = "canus-latch"

item.order = "c[combinators]-d[canus-latch]"

data:extend({ item })
