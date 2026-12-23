local effects = require("__core__.lualib.surface-render-parameter-effects")
local graphics = require("generated.canus-space-visuals")

local planet = table.deepcopy(data.raw["planet"]["vulcanus"])

planet.name = "canus-canus"

planet.icon = graphics.icon
planet.icon_size = graphics.icon_size
planet.starmap_icon = graphics.starmap_icon
planet.starmap_icon_size = graphics.starmap_icon_size
planet.magnitude = 1.4
planet.platform_procession_set = graphics.platform_procession_set()
planet.platform_surface_render_parameters = graphics.platform_surface_render_parameters()
planet.procession_graphic_catalogue = graphics.procession_graphic_catalogue(data.raw["planet"]["aquilo"]["procession_graphic_catalogue"])
planet.planet_procession_set = graphics.planet_procession_set()

planet.label_orientation = 0.35
planet.parked_platforms_orientation = 0.6

planet.order = "e[canus]"

planet.distance = nil
planet.orientation = nil
planet.orbit = {
    parent = { type = "space-location", name = "star" },
    distance = 22,
    orientation = 0.45,
}

planet.surface_properties = {
    ["day-night-cycle"] = 2 * 60 * 60,
    ["solar-power"] = 600,
    ["gravity"] = 1,
    ["pressure"] = 50,
    ["magnetic-field"] = 5,
}

planet.map_gen_settings = {
    autoplace_controls = {
        canus_hydrocarbon = {},
        canus_tar = {},
        ice = {},
        canus_stone = {},
    },
    autoplace_settings = {
        tile = {
            settings = {
                ["canus-ice"] = {},
                ["canus-rock"] = {},
            }
        },
        entity = {
            settings = {
                ["canus-hydrocarbon"] = {},
                ["canus-tar-vent"] = {},
                ["ice"] = {},
                ["stone"] = {},
            }
        }
    },
    cliff_settings = {
        name = "cliff-vulcanus",
        cliff_elevation_0 = 10,
        cliff_elevation_interval = 10,
        richness = 1,
    },
    property_expression_names = {
        cliff_elevation = "canus_cliff_elevation",
        cliffiness = "canus_cliffiness",
        ["entity:stone:probability"] = "canus_stone_probability",
        ["entity:stone:richness"] = "canus_stone_richness",
    },
}

planet.player_effects = nil              
planet.ticks_between_player_effects = nil

local clouds = effects.default_clouds_effect_properties()
clouds.opacity = 0
clouds.opacity_at_night = 0

planet.surface_render_parameters = {
    clouds = clouds,
}

PlanetsLib:extend({ planet })
