local visuals = require("generated.hydrocarbon-visuals")

local fluid = table.deepcopy(data.raw["fluid"]["crude-oil"])

fluid.name = "canus-hydrocarbons"

fluid.subgroup = "fluid"
fluid.order = "b[new-fluid]-d[canus]-b[hydrocarbons]"

fluid.icon = visuals.fluid_icon
fluid.icons = nil
fluid.base_color = visuals.base_color
fluid.flow_color = visuals.flow_color
fluid.auto_barrel = false

data:extend({ fluid })
