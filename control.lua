local canus = require("scripts.canus.canus")
local flywheel = require("scripts.flywheel.flywheel")
require("scripts.latch_handoff")

local function init()
    flywheel.init()
end

script.on_init(init)
script.on_configuration_changed(init)

script.on_event(defines.events.on_surface_created, canus.on_surface_created)

local built_filter = {
    { filter = "name", name = "canus-flywheel" },

}

local function on_built(event)
    local name = event.entity.name
    if name == "canus-flywheel" then
        flywheel.on_built(event)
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

script.on_event(defines.events.on_gui_opened, function(event)
    flywheel.on_opened(event)
end)
script.on_event(defines.events.on_gui_closed, function(event)
    flywheel.on_closed(event)
end)

script.on_event(defines.events.on_gui_checked_state_changed, function(event)
    flywheel.on_checked_changed(event)
end)

script.on_event(defines.events.on_gui_elem_changed, function(event)
    flywheel.on_elem_changed(event)
end)

script.on_nth_tick(flywheel.INTERVAL, flywheel.update)

script.on_event(defines.events.on_tick, function(event)
    flywheel.visuals_update(event)
end)
script.on_nth_tick(canus.INTERVAL, canus.solar_wind_update)
