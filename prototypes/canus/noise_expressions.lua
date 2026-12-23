local biome_warp_x = {
    type = "noise-expression",
    name = "canus_biome_warp_x",

    expression = "x + 90 * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 500, octaves = 3, input_scale = 1/260}\z
        + 14 * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 508, octaves = 3, input_scale = 1/45}",
}

data:extend({ biome_warp_x })

local biome_warp_y = {
    type = "noise-expression",
    name = "canus_biome_warp_y",

    expression = "y + 90 * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 501, octaves = 3, input_scale = 1/260}\z
        + 14 * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 509, octaves = 3, input_scale = 1/45}",
}

data:extend({ biome_warp_y })

local outcrop = {
    type = "noise-expression",
    name = "canus_outcrop",

    expression = "base + fray * clamp(1 - abs(base) / fray_band, 0, 1)",

    local_expressions = {
        base = "multioctave_noise{x = canus_biome_warp_x, y = canus_biome_warp_y, persistence = 0.55, seed0 = map_seed, seed1 = 502, octaves = 3, input_scale = 1/scale}\z
            + 0.06 * multioctave_noise{x = canus_biome_warp_x, y = canus_biome_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 510, octaves = 2, input_scale = 1/50}\z
            + bias + start_boost * clamp(1 - distance / start_radius, 0, 1)",
        fray = "lobe_strength * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 511, octaves = 2, input_scale = 1/lobe_scale}\z
            + edge_strength * multioctave_noise{x = x, y = y, persistence = 0.6, seed0 = map_seed, seed1 = 512, octaves = 2, input_scale = 1/edge_scale}",
        scale = "380",
        bias = "-0.1",
        start_boost = "1.2",
        start_radius = "220",
        fray_band = "0.12",
        lobe_strength = "0.03",
        lobe_scale = "16",
        edge_strength = "0.015",
        edge_scale = "5",
    },
}

data:extend({ outcrop })

local function crater_spots(radius_expression)
    return "spot_noise{x = x + wobble_x, y = y + wobble_y, seed0 = map_seed, seed1 = 503,\z
        region_size = 512,\z
        candidate_spot_count = 4,\z
        suggested_minimum_candidate_point_spacing = 180,\z
        skip_span = 1, skip_offset = 0,\z
        density_expression = per_region * 1050 / (512 * 512),\z
        spot_quantity_expression = 1.0472 * radius * radius,\z
        spot_radius_expression = " .. radius_expression .. ",\z
        hard_region_target_quantity = 0,\z
        spot_favorability_expression = clamp((distance - 250) / 100, 0, 1),\z
        basement_value = -1,\z
        maximum_spot_basement_radius = 120}"
end

local crater_shape = {
    radius = "14 + 36 * abs(basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 504, input_scale = 1/170})",
    per_region = "1",
    wobble_x = "4 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 505, input_scale = 1/14}",
    wobble_y = "4 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 506, input_scale = 1/14}",
}

local crater = {
    type = "noise-expression",
    name = "canus_crater",

    expression = crater_spots("radius"),

    local_expressions = table.deepcopy(crater_shape),
}

data:extend({ crater })

local crater_stone_mask_locals = table.deepcopy(crater_shape)
crater_stone_mask_locals.stone_share = "0.3"
crater_stone_mask_locals.kept = "random_penalty_between(0, 1, 7431) < stone_share"

local crater_stone_mask = {
    type = "noise-expression",
    name = "canus_crater_stone_mask",

    expression = crater_spots("if(kept, radius, 120)"),

    local_expressions = crater_stone_mask_locals,
}

data:extend({ crater_stone_mask })

local crater_stone_radius = {
    type = "noise-expression",
    name = "canus_crater_stone_radius",

    expression = "5 + 0.12 * canus_crater_radius",
}

data:extend({ crater_stone_radius })

local crater_stone = {
    type = "noise-expression",
    name = "canus_crater_stone",

    expression = "canus_crater_stone_radius - canus_crater_radius * (1 - canus_crater_stone_mask)\z
        + edge * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7432, input_scale = 1/4}",

    local_expressions = {
        edge = "1.2",
    },
}

data:extend({ crater_stone })

local crater_stone_richness = {
    type = "noise-expression",
    name = "canus_crater_stone_richness",

    expression = "control:canus_stone:richness * total / (2.618 * canus_crater_stone_radius * canus_crater_stone_radius)\z
        * (0.5 + clamp(canus_crater_stone / canus_crater_stone_radius, 0, 1))",

    local_expressions = {
        total = "1200000 + 25000 * (canus_crater_radius - 14)",
    },
}

data:extend({ crater_stone_richness })

local biome_outcroppings = {
    type = "noise-expression",
    name = "canus_biome_outcroppings",

    expression = "min(canus_outcrop, -canus_biome_craters)",
}

data:extend({ biome_outcroppings })

local biome_fields = {
    type = "noise-expression",
    name = "canus_biome_fields",

    expression = "min(-canus_outcrop, -canus_biome_craters)",
}

data:extend({ biome_fields })

local biome_craters = {
    type = "noise-expression",
    name = "canus_biome_craters",

    expression = "canus_crater + 0.11",
}

data:extend({ biome_craters })

local crater_floor = {
    type = "noise-expression",
    name = "canus_crater_floor",

    expression = "canus_crater - 0.15",
}

data:extend({ crater_floor })

local crater_radius = {
    type = "noise-expression",
    name = "canus_crater_radius",

    expression = "14 + 36 * abs(basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 504, input_scale = 1/170})",
}

data:extend({ crater_radius })

local crater_depth = {
    type = "noise-expression",
    name = "canus_crater_depth",

    expression = "canus_crater * canus_crater_radius",
}

data:extend({ crater_depth })

local crater_fill = {
    type = "noise-expression",
    name = "canus_crater_fill",

    expression = "clamp((canus_crater_age - young_age) / age_span, 0, 1)",

    local_expressions = {
        young_age = "-1.2",
        age_span = "0.8",
    },
}

data:extend({ crater_fill })

local crater_age = {
    type = "noise-expression",
    name = "canus_crater_age",

    expression = "basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 540, input_scale = 1/300}",
}

data:extend({ crater_age })

local biome_craters_ice = {
    type = "noise-expression",
    name = "canus_biome_craters_ice",

    expression = "min(canus_biome_craters, min(-canus_outcrop,\z
        canus_crater - (1 - 1.15 * canus_crater_fill) + 0.04 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 541, input_scale = 1/10}))",
}

data:extend({ biome_craters_ice })

local biome_craters_rock = {
    type = "noise-expression",
    name = "canus_biome_craters_rock",

    expression = "min(canus_biome_craters, -canus_biome_craters_ice)",
}

data:extend({ biome_craters_rock })

local warp_x = {
    type = "noise-expression",
    name = "canus_warp_x",

    expression = "x + 35 * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 420, octaves = 3, input_scale = 1/150}\z
        + 6 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 422, input_scale = 1/18}",
}

data:extend({ warp_x })

local warp_y = {
    type = "noise-expression",
    name = "canus_warp_y",

    expression = "y + 35 * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 421, octaves = 3, input_scale = 1/150}\z
        + 6 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 423, input_scale = 1/18}",
}

data:extend({ warp_y })

local height_base = {
    type = "noise-expression",
    name = "canus_height_base",

    expression = "0.75 * multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.55, seed0 = map_seed, seed1 = 400, octaves = 5, input_scale = 1/110}\z
        + ridge_weight * (0.5 - abs(basis_noise{x = canus_warp_x, y = canus_warp_y, seed0 = map_seed, seed1 = 402, input_scale = 1/90}))\z
        + region_weight * multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 401, octaves = 2, input_scale = 1/region_scale}\z
        - lake_depth * max(0, multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 450, octaves = 3, input_scale = 1/lake_scale} - lake_threshold)\z
        + 0.6 * clamp(1 - distance / 40, 0, 1)",

    local_expressions = {
        ridge_weight = "0.4",
        region_weight = "0.25",
        region_scale = "300",
        lake_scale = "55",
        lake_threshold = "0.3",
        lake_depth = "2.5",
    },
}

data:extend({ height_base })

local islet_noise = {
    type = "noise-expression",
    name = "canus_islet_noise",

    expression = "multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 460, octaves = 2, input_scale = 1/20}",
}

data:extend({ islet_noise })

local height_cliff = {
    type = "noise-expression",
    name = "canus_height_cliff",

    expression = "canus_height_base\z
        - pond_depth * max(0, multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 461, octaves = 2, input_scale = 1/pond_scale} - pond_threshold)\z
        + islet_height * max(0, canus_islet_noise - islet_threshold)",

    local_expressions = {
        pond_scale = "16",
        pond_threshold = "0.4",
        pond_depth = "2",
        islet_threshold = "0.3",
        islet_height = "2",
    },
}

data:extend({ height_cliff })

local height = {
    type = "noise-expression",
    name = "canus_height",

    expression = "canus_height_cliff\z
        + texture_weight * multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 462, octaves = 2, input_scale = 1/24}",

    local_expressions = {
        texture_weight = "0.1",
    },
}

data:extend({ height })

local ice_line = {
    type = "noise-expression",
    name = "canus_ice_line",

    expression = "ice_level\z
        + edge_rise * (1 - clamp(canus_biome_outcroppings / edge_width, 0, 1))\z
        - core_boost * clamp((canus_biome_outcroppings - edge_width) / core_width, 0, 1)",

    local_expressions = {
        ice_level = "0.05",
        edge_width = "0.35",
        edge_rise = "0.7",
        core_width = "0.25",
        core_boost = "0.25",
    },
}

data:extend({ ice_line })

local oil_noise = {
    type = "noise-expression",
    name = "canus_oil_noise",

    expression = "multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.6, seed0 = map_seed, seed1 = 410, octaves = 4, input_scale = 1/35}",
}

data:extend({ oil_noise })

local biome_outcroppings_rock = {
    type = "noise-expression",
    name = "canus_biome_outcroppings_rock",

    expression = "min(canus_height - canus_ice_line, canus_biome_outcroppings)",
}

data:extend({ biome_outcroppings_rock })

local biome_outcroppings_oil = {
    type = "noise-expression",
    name = "canus_biome_outcroppings_oil",

    expression = "min(canus_biome_outcroppings, 2 * (oil_level + oil_shore * canus_oil_noise - canus_height))",

    local_expressions = {
        oil_level = "-0.45",
        oil_shore = "0.12",
    },
}

data:extend({ biome_outcroppings_oil })

local biome_outcroppings_ice = {
    type = "noise-expression",
    name = "canus_biome_outcroppings_ice",

    expression = "min(min(canus_biome_outcroppings, -canus_biome_outcroppings_rock), -canus_biome_outcroppings_oil)",
}

data:extend({ biome_outcroppings_ice })

local tar_probability = {
    type = "noise-expression",
    name = "canus_tar_probability",

    expression = "(control:canus_tar:size > 0) * (canus_biome_outcroppings_oil > 0.15)\z
        * (canus_islet_noise < islet_clear) * 0.00075 * control:canus_tar:frequency",

    local_expressions = {
        islet_clear = "0.05",
    },
}

data:extend({ tar_probability })

local tar_richness = {
    type = "noise-expression",
    name = "canus_tar_richness",

    expression = "control:canus_tar:richness * random_penalty_between(0.5, 1, 1) * 200000",
}

data:extend({ tar_richness })

local hydrocarbon_probability = {
    type = "noise-expression",
    name = "canus_hydrocarbon_probability",

    expression = "(control:canus_hydrocarbon:size > 0) * (canus_biome_outcroppings_oil > 0.2)\z
        * (canus_islet_noise < islet_clear) * 0.00025 * control:canus_hydrocarbon:frequency",

    local_expressions = {
        islet_clear = "0.05",
    },
}

data:extend({ hydrocarbon_probability })

local hydrocarbon_richness = {
    type = "noise-expression",
    name = "canus_hydrocarbon_richness",

    expression = "control:canus_hydrocarbon:richness * random_penalty_between(0.6, 1, 1) * 100",
}

data:extend({ hydrocarbon_richness })

local stone_spots = {
    type = "noise-expression",
    name = "canus_stone_spots",

    expression = "spot_noise{x = x + wobble_x, y = y + wobble_y, seed0 = map_seed, seed1 = 7411,\z
        region_size = 256,\z
        candidate_spot_count = 8,\z
        suggested_minimum_candidate_point_spacing = 64,\z
        skip_span = 1, skip_offset = 0,\z
        density_expression = 20000 / (256 * 256),\z
        spot_quantity_expression = 20000,\z
        spot_radius_expression = spot_radius,\z
        hard_region_target_quantity = 0,\z
        spot_favorability_expression = canus_biome_outcroppings_rock,\z
        basement_value = -1,\z
        maximum_spot_basement_radius = 16}",

    local_expressions = {
        spot_radius = "4 + 6 * abs(basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7412, input_scale = 1/90})",
        wobble_x = "5 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7413, input_scale = 1/9}",
        wobble_y = "5 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7414, input_scale = 1/9}",
    },
}

data:extend({ stone_spots })

local stone_probability = {
    type = "noise-expression",
    name = "canus_stone_probability",

    expression = "(control:canus_stone:size > 0) * max(\z
        (canus_stone_spots > 0) * (canus_biome_outcroppings_rock > 0),\z
        canus_crater_stone > 0)",
}

data:extend({ stone_probability })

local stone_richness = {
    type = "noise-expression",
    name = "canus_stone_richness",

    expression = "if(canus_crater_stone > 0,\z
        canus_crater_stone_richness,\z
        control:canus_stone:richness * (100 + min(canus_stone_spots, 300)))",
}

data:extend({ stone_richness })

local cliff_elevation = {
    type = "noise-expression",
    name = "canus_cliff_elevation",

    expression = "if(canus_crater > -0.3,\z
        10 + max(-4, 10 * (ring_extent * canus_crater_radius - canus_crater_depth) / ring_spacing),\z
        if(canus_biome_outcroppings > 0,\z
            10 + clamp(20 * min(canus_height_cliff - canus_ice_line, canus_biome_outcroppings), -4, 4),\z
            10 + ice_cliff_steps * canus_fields_height))",

    local_expressions = {
        ring_spacing = "8",
        ring_extent = "0.35",
        ice_cliff_steps = "8",
    },
}

data:extend({ cliff_elevation })

local cliffiness = {
    type = "noise-expression",
    name = "canus_cliffiness",

    expression = "max(\z
        (canus_crater > -0.05) * (canus_crater_depth < ring_extent * canus_crater_radius + 2)\z
            * (basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 432, input_scale = 1/rim_gap_scale} > rim_gaps),\z
        (canus_crater < -0.6) * max(\z
            (canus_biome_outcroppings > 0.05) * (multioctave_noise{x = x, y = y, persistence = 0.5, seed0 = map_seed, seed1 = 431, octaves = 2, input_scale = 1/150} > cliff_share),\z
            canus_fields_cliffy > 0.05))",

    local_expressions = {
        cliff_share = "-0.4",
        rim_gaps = "-0.35",
        rim_gap_scale = "18",
        ring_extent = "0.35",
    },
}

data:extend({ cliffiness })

local biome_fields_rock = {
    type = "noise-expression",
    name = "canus_biome_fields_rock",

    expression = "min(canus_biome_fields - 0.05,\z
        multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 520, octaves = 2, input_scale = 1/rock_scale} - rock_threshold)",

    local_expressions = {
        rock_scale = "25",
        rock_threshold = "1.6",
    },
}

data:extend({ biome_fields_rock })

local biome_fields_ice = {
    type = "noise-expression",
    name = "canus_biome_fields_ice",

    expression = "min(canus_biome_fields, -canus_biome_fields_rock)",
}

data:extend({ biome_fields_ice })

local fields_cliffy = {
    type = "noise-expression",
    name = "canus_fields_cliffy",

    expression = "min(canus_biome_fields - 0.05,\z
        multioctave_noise{x = canus_biome_warp_x, y = canus_biome_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 530, octaves = 2, input_scale = 1/zone_scale} - zone_threshold)",

    local_expressions = {
        zone_scale = "220",
        zone_threshold = "1.2",
    },
}

data:extend({ fields_cliffy })

local fields_height = {
    type = "noise-expression",
    name = "canus_fields_height",

    expression = "multioctave_noise{x = canus_warp_x, y = canus_warp_y, persistence = 0.5, seed0 = map_seed, seed1 = 531, octaves = 3, input_scale = 1/70}",
}

data:extend({ fields_height })

local ice_spots = {
    type = "noise-expression",
    name = "canus_ice_spots",

    expression = "spot_noise{x = x + wobble_x, y = y + wobble_y, seed0 = map_seed, seed1 = 7311,\z
        region_size = 256,\z
        candidate_spot_count = 8,\z
        suggested_minimum_candidate_point_spacing = 96,\z
        skip_span = 1, skip_offset = 0,\z
        density_expression = 300000 / (256 * 256),\z
        spot_quantity_expression = 200000,\z
        spot_radius_expression = spot_radius,\z
        hard_region_target_quantity = 0,\z
        spot_favorability_expression = canus_fields_cliffy,\z
        basement_value = -1,\z
        maximum_spot_basement_radius = 40}",

    local_expressions = {
        spot_radius = "14 + 14 * abs(basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7312, input_scale = 1/90})",
        wobble_x = "6 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7313, input_scale = 1/12}",
        wobble_y = "6 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7314, input_scale = 1/12}",
    },
}

data:extend({ ice_spots })

local ice_spots_lowland = {
    type = "noise-expression",
    name = "canus_ice_spots_lowland",

    expression = "spot_noise{x = x + wobble_x, y = y + wobble_y, seed0 = map_seed, seed1 = 7321,\z
        region_size = 256,\z
        candidate_spot_count = 16,\z
        suggested_minimum_candidate_point_spacing = 48,\z
        skip_span = 1, skip_offset = 0,\z
        density_expression = per_region * (1 + near_start_extra * clamp(1 - distance / 300, 0, 1)) * 40000 / (256 * 256),\z
        spot_quantity_expression = 40000,\z
        spot_radius_expression = spot_radius,\z
        hard_region_target_quantity = 0,\z
        spot_favorability_expression = canus_biome_outcroppings_ice,\z
        basement_value = -1,\z
        maximum_spot_basement_radius = 24}",

    local_expressions = {
        per_region = "1",
        near_start_extra = "1",
        spot_radius = "7 + 5 * abs(basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7322, input_scale = 1/60})",
        wobble_x = "3 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7323, input_scale = 1/8}",
        wobble_y = "3 * basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 7324, input_scale = 1/8}",
    },
}

data:extend({ ice_spots_lowland })

local ice_probability = {
    type = "noise-expression",
    name = "canus_ice_probability",

    expression = "(control:ice:size > 0) * max(\z
        (canus_ice_spots > 0) * (canus_fields_cliffy > 0),\z
        (canus_ice_spots_lowland > 0) * (canus_biome_outcroppings_ice > 0))",
}

data:extend({ ice_probability })

local ice_richness = {
    type = "noise-expression",
    name = "canus_ice_richness",

    expression = "control:ice:richness * if(canus_biome_outcroppings > 0,\z
        (lowland_base + lowland_peak * min(canus_ice_spots_lowland, 400)) * (1 + near_start_richer * near_start),\z
        1000 + 40 * min(canus_ice_spots, 400))",

    local_expressions = {
        lowland_base = "300",
        lowland_peak = "5",
        near_start = "clamp(1 - distance / 300, 0, 1)",
        near_start_richer = "1",
    },
}

data:extend({ ice_richness })