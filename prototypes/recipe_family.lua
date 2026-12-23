local TINTS = require("scripts.flywheel.recipe-tints")

local INGREDIENT_LEVELS = {1.0, 1.2, 1.5}
local LEVELS = 3
local RESULT_LEVELS = {0.8, 1.2, 1.5}

local function make_family(family)
    local recipes = {}

    for level = family.min_level or 1, LEVELS do
        local ingredients = {}
        for _, ingredient in ipairs(family.ingredients) do
            local amount = ingredient.amount * INGREDIENT_LEVELS[level]

            table.insert(ingredients, { type = ingredient.type, name = ingredient.name, amount = amount })
        end

        local results = {}
        for _, result in ipairs(family.results) do
            if result.type == "fluid" then
                local amount = 0

                local unlock = result.unlock or 1
                if unlock <= level then
                    amount = result.amount * RESULT_LEVELS[level]
                end

                table.insert(results, { type = result.type, name = result.name, amount = amount })
            elseif result.type == "item" then
                local unlocked = (result.unlock or 1) <= level
                local entry = { type = "item", name = result.name, amount = result.amount }

                if result.independent_probability then
                    entry.independent_probability = unlocked and result.independent_probability * RESULT_LEVELS[level] or 0
                elseif not unlocked then
                    entry.amount = 0
                end

                table.insert(results, entry)
            end
        end

        local recipe = {
            type = "recipe",
            name = family.name .. "-level-" .. level,
            localised_name = { "", { "recipe-name." .. family.name }, " (level " .. level .. ")" },

            icon = family.icon,
            icon_size = 64,

            categories = { "canus-flywheel" },
            subgroup = family.subgroup or "canus-processes",
            order = (family.order or family.name) .. "-" .. level,

            enabled = false,
            
            energy_required = family.energy_required,
            surface_conditions = family.surface_conditions,
            allow_productivity = true,
            
            crafting_machine_tint = TINTS[family.name] or error("recipe-tints.lua has no tint for family '" .. family.name .. "'"),
            hide_from_signal_gui = false,
            
            ingredients = ingredients,
            results = results
        } 

        table.insert(recipes, recipe)
    end

    return recipes
end

return { make_family = make_family }
