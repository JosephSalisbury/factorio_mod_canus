require("prototypes.canus.lowlands")

for _, lab in pairs(data.raw["lab"]) do
    local accepted = false

    for _, input in pairs(lab.inputs) do
        if input == "canus-hydrocarbon-science-pack" then
            accepted = true
        end
    end

    if not accepted then
        table.insert(lab.inputs, "canus-hydrocarbon-science-pack")
    end
end

local rocket_fuel_productivity = data.raw["technology"]["rocket-fuel-productivity"]
local present = false

for _, effect in pairs(rocket_fuel_productivity.effects) do
    if effect.type == "change-recipe-productivity" and effect.recipe == "canus-hydrocarbons-rocket-fuel" then
        present = true
    end
end

if not present then
    table.insert(rocket_fuel_productivity.effects, {
        type = "change-recipe-productivity",
        recipe = "canus-hydrocarbons-rocket-fuel",
        change = 0.1,
    })
end
