local collision_mask_util = require("collision-mask-util")

local ALLOWED = {
    ["burner-mining-drill"] = true,
    ["electric-mining-drill"] = true,
    ["big-mining-drill"] = true,

    ["pumpjack"] = true,
    ["canus-wellhead"] = true,

    ["pipe"] = true,
    ["pipe-to-ground"] = true,
    ["pump"] = true,

    ["transport-belt"] = true,
    ["fast-transport-belt"] = true,
    ["express-transport-belt"] = true,
    ["turbo-transport-belt"] = true,

    ["underground-belt"] = true,
    ["fast-underground-belt"] = true,
    ["express-underground-belt"] = true,
    ["turbo-underground-belt"] = true,

    ["splitter"] = true,
    ["fast-splitter"] = true,
    ["express-splitter"] = true,
    ["turbo-splitter"] = true,

    ["small-electric-pole"] = true,
    ["medium-electric-pole"] = true,

    ["small-lamp"] = true,

    ["rail-support"] = true,
}

local MOBILE = {
    ["artillery-wagon"] = true,
    ["capture-robot"] = true,
    ["car"] = true,
    ["cargo-wagon"] = true,
    ["combat-robot"] = true,
    ["construction-robot"] = true,
    ["fluid-wagon"] = true,
    ["locomotive"] = true,
    ["logistic-robot"] = true,
    ["spider-vehicle"] = true,
}

local function is_player_built(prototype)
    for _, flag in pairs(prototype.flags or {}) do
        if flag == "player-creation" then return true end
    end
    return false
end

for type_name in pairs(defines.prototypes.entity) do
    if not MOBILE[type_name] then
        for name, prototype in pairs(data.raw[type_name] or {}) do
            if is_player_built(prototype) and not ALLOWED[name] then
                local mask = collision_mask_util.get_mask(prototype)
                mask.layers.canus_lowland = true
                prototype.collision_mask = mask
            end
        end
    end    
end

local default_masks = data.raw["utility-constants"]["default"].default_collision_masks

for _, ramp in pairs(data.raw["rail-ramp"]) do
    local mask = table.deepcopy(ramp.collision_mask_allow_on_deep_oil_ocean or default_masks["rail-ramp/allow_on_deep_oil_ocean"])
    mask.layers.canus_lowland = true
    ramp.collision_mask_allow_on_deep_oil_ocean = mask
end

data.raw["item"]["stone-brick"].place_as_tile.condition.layers.canus_lowland = true
table.insert(data.raw["item"]["foundation"].place_as_tile.tile_condition, "canus-ice")
