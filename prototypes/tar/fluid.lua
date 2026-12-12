local visuals = require("generated.tar-visuals")

local fluid = table.deepcopy(data.raw["fluid"]["crude-oil"])

fluid.name = "canus-tar"

fluid.subgroup = "fluid"
fluid.order = "b[new-fluid]-d[canus]-a[tar]"

fluid.icon = visuals.fluid_icon
fluid.icons = nil
fluid.base_color = visuals.base_color
visuals.flow_color = visuals.flow_color

fluid.auto_barrel = false

data:extend({ fluid })
