local solar_wind = require("generated.solar-wind")

local function on_surface_created(event)
    local surface = game.surfaces[event.surface_index]
    if surface.name ~= "canus-canus" then return end

    surface.dawn    = 0.95
    surface.morning = 0.90
    surface.dusk    = 0.05
    surface.evening = 0.10

    surface.min_brightness = 0.05

    surface.wind_orientation = 0.29
    surface.wind_orientation_change = 0
    surface.wind_speed = 0.06
end

return {
    on_surface_created = on_surface_created,

    INTERVAL = solar_wind.INTERVAL,
    solar_wind_update = solar_wind.on_nth_tick,
}
