local canus = require("scripts.canus.canus")
local flywheel = require("scripts.flywheel.flywheel")
local latch = require("scripts.latch.latch")

local function init()
    flywheel.init()
    latch.init()
end

script.on_init(init)
script.on_configuration_changed(init)

script.on_event(defines.events.on_surface_created, canus.on_surface_created)

local built_filter = {
    { filter = "name", name = "canus-flywheel" },
    { filter = "name", name = latch.NAME },

}

local function on_built(event)
    local name = event.entity.name
    if name == "canus-flywheel" then
        flywheel.on_built(event)
    elseif name == latch.NAME then
        latch.on_built(event)
    end
end

for _, e in pairs({
    "on_built_entity",
    "on_robot_built_entity",
    "script_raised_built",
    "script_raised_revive",
    "on_space_platform_built_entity",
}) do
    script.on_event(defines.events[e], on_built, built_filter)
end

local removed_filter = {
    { filter = "name", name = latch.NAME },
}

for _, e in pairs({
    "on_player_mined_entity",
    "on_robot_mined_entity",
    "on_space_platform_mined_entity",
    "on_entity_died",
    "script_raised_destroy",
}) do
    script.on_event(defines.events[e], latch.on_removed, removed_filter)
end

script.on_event(defines.events.on_gui_opened, function(event)
    flywheel.on_opened(event)
    latch.on_opened(event)
end)
script.on_event(defines.events.on_gui_closed, function(event)
    flywheel.on_closed(event)
    latch.on_closed(event)
end)

script.on_event(defines.events.on_gui_click, latch.on_click)
script.on_event(defines.events.on_gui_selection_state_changed, latch.on_selection_changed)
script.on_event(defines.events.on_gui_text_changed, latch.on_text_changed)
script.on_event(defines.events.on_gui_confirmed, latch.on_confirmed)
script.on_event(defines.events.on_gui_value_changed, latch.on_value_changed)

script.on_event(defines.events.on_string_translated, latch.on_translated)

script.on_event(defines.events.on_player_setup_blueprint, latch.on_setup_blueprint)
script.on_event(defines.events.on_entity_settings_pasted, latch.on_settings_pasted)
script.on_event(defines.events.on_player_rotated_entity, latch.on_rotated)
script.on_event(defines.events.on_player_flipped_entity, latch.on_rotated)

script.on_event(defines.events.on_gui_checked_state_changed, function(event)
    latch.on_checked_changed(event)
    flywheel.on_checked_changed(event)
end)

script.on_event(defines.events.on_gui_elem_changed, function(event)
    latch.on_elem_changed(event)
    flywheel.on_elem_changed(event)
end)

script.on_nth_tick(flywheel.INTERVAL, flywheel.update)

script.on_event(defines.events.on_tick, function(event)
    flywheel.visuals_update(event)
    if event.tick % 6 == 0 then latch.update() end
end)
script.on_nth_tick(canus.INTERVAL, canus.solar_wind_update)
