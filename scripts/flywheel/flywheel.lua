local visuals = require("generated.flywheel-visuals")

local MIN_RPM = 5
local MAX_RPM = 3500
local LEVEL_TWO_RPM = 2000
local LEVEL_THREE_RPM = 3000
local RECIPE_GRACE_RPM = 100
local LEVEL_SPEED = { 80, 140, 240 }
local LEVEL_POWER = { 100, 180, 300 }
local CHECK_INTERVAL = 10
local SPIN_UP_HALF_LIFE_SECONDS = 45
local SPIN_DOWN_HALF_LIFE_SECONDS = 10
local GROWTH_FACTOR = 1 - 0.5 ^ (CHECK_INTERVAL / (SPIN_UP_HALF_LIFE_SECONDS * 60))
local DECAY_FACTOR = 0.5 ^ (CHECK_INTERVAL / (SPIN_DOWN_HALF_LIFE_SECONDS * 60))
local PANEL = "flywheel_panel"
local RPM_BAR_COLOUR = { 0.30, 0.58, 1.0 }
local DEFAULT_LEVEL_SIGNAL = { type = "virtual", name = "signal-L" }
local DEFAULT_RPM_SIGNAL = { type = "virtual", name = "signal-R" }
local LABEL_ON = { 1, 1, 1 }
local LABEL_OFF = { 0.6, 0.6, 0.6 }

local function init()
    storage.flywheels = storage.flywheels or {}

    visuals.init()
    visuals.rebuild_all()
end

local function on_built(event)
    local entity = event.entity

    local flywheel_beacon = entity.surface.create_entity{
        name = "canus-flywheel-beacon",

        position = entity.position,
        force = entity.force,
    }

    local flywheel_constant_combinator = entity.surface.create_entity{
        name = "canus-flywheel-constant-combinator",

        position = entity.position,
        force = entity.force,
    }

    storage.flywheels[entity.unit_number] = {
        entity = entity,

        beacon = flywheel_beacon,
        constant_combinator = flywheel_constant_combinator,
    }

    visuals.add(entity)
end

-- the signals a flywheel outputs on: unset falls back to the default, false means the player cleared it
local function level_signal(flywheel)
    if flywheel.level_signal == nil then return DEFAULT_LEVEL_SIGNAL end
    return flywheel.level_signal or nil
end

local function rpm_signal(flywheel)
    if flywheel.rpm_signal == nil then return DEFAULT_RPM_SIGNAL end
    return flywheel.rpm_signal or nil
end

-- true if a player (not this script) has wired the flywheel
local function player_wired(entity)
    for _, id in pairs({ defines.wire_connector_id.circuit_red, defines.wire_connector_id.circuit_green }) do
        local connector = entity.get_wire_connector(id, false)
        if connector then
            for _, c in pairs(connector.connections) do
                if c.origin == defines.wire_origin.player then return true end
            end
        end
    end
    return false
end

local function subheader(parent, name, caption)
    local head = parent.add{ type = "frame", name = name, style = "subheader_frame", direction = "horizontal" }
    head.style.horizontally_stretchable = true
    head.add{ type = "label", style = "subheader_caption_label", caption = caption }
    return head
end

-- a "Read ..." tick box with its "Control signal" below, like the heating tower's: indented a little, with the signal
-- button straight after the label
local function read_option(parent, name, caption)
    local box = parent.add{ type = "flow", name = name, direction = "vertical" }
    box.style.vertical_spacing = 4
    box.add{ type = "checkbox", name = "read", style = "caption_checkbox", caption = caption, state = false,
             tags = { flywheel_action = name } }

    local row = box.add{ type = "flow", name = "row", direction = "horizontal" }
    row.style.vertical_align = "center"
    row.style.horizontal_spacing = 8
    row.style.left_margin = 14
    local label = row.add{ type = "label", name = "label", caption = { "canus-flywheel.control-signal" } }
    label.style.font_color = LABEL_OFF
    row.add{ type = "choose-elem-button", name = "signal", style = "slot_button_in_shallow_frame", elem_type = "signal",
             tags = { flywheel_action = name .. "_signal" } }
end

local function build_panel(player)
    local relative = player.gui.relative
    if relative[PANEL] then relative[PANEL].destroy() end

    local frame = relative.add{
        type = "frame",
        name = PANEL,
        caption = { "canus-flywheel.status" },
        direction = "vertical",
        anchor = {
            gui = defines.relative_gui_type.assembling_machine_gui,
            position = defines.relative_gui_position.right,
            name = "canus-flywheel",
        },
    }

    local inner = frame.add{ type = "frame", name = "inner", style = "inside_shallow_frame", direction = "vertical" }
    inner.style.width = 300

    -- RPM: the level, the next threshold, then the bar
    subheader(inner, "rpm_head", { "canus-flywheel.rpm-title" })
    local body = inner.add{ type = "flow", name = "body", direction = "vertical" }
    body.style.padding = 12
    body.style.vertical_spacing = 6
    body.add{ type = "label", name = "level", style = "bold_label" }
    body.add{ type = "label", name = "next" }
    local progress = body.add{ type = "progressbar", name = "rpm_bar", style = "production_progressbar" }
    progress.style.horizontally_stretchable = true
    progress.style.color = RPM_BAR_COLOUR

    -- additional output: only while a wire is connected, like the circuit connection panel
    subheader(inner, "output_head", { "canus-flywheel.additional-output" })
    local output = inner.add{ type = "flow", name = "output", direction = "vertical" }
    output.style.padding = 12
    output.style.vertical_spacing = 8
    read_option(output, "read_level", { "canus-flywheel.read-level" })
    output.add{ type = "line" }
    read_option(output, "read_rpm", { "canus-flywheel.read-rpm" })

    return frame
end

-- 3000 -> "3,000"
local function thousands(n)
    local text = tostring(math.floor(n))
    local result = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (result:gsub("^,", ""))
end

local function refresh_option(box, on, signal)
    box.read.state = on
    box.row.signal.elem_value = signal
    box.row.signal.enabled = on
    box.row.label.style.font_color = on and LABEL_ON or LABEL_OFF
end

local function refresh_panel(player, flywheel)
    local frame = player.gui.relative[PANEL]
    if not (frame and flywheel) then return end

    local inner = frame.inner
    local body = inner.body
    local rpm, level = flywheel.rpm or 0, flywheel.level or 1
    local next_rpm = ({ LEVEL_TWO_RPM, LEVEL_THREE_RPM })[level]

    body.level.caption = { "canus-flywheel.level", level }
    body.next.caption = next_rpm and { "canus-flywheel.next-level", level + 1, thousands(next_rpm) }
        or { "canus-flywheel.top-level" }
    body.rpm_bar.value = math.max(0, math.min(1, rpm / MAX_RPM))
    body.rpm_bar.caption = { "canus-flywheel.rpm-bar", thousands(rpm), thousands(MAX_RPM) }

    local wired = player_wired(flywheel.entity)
    inner.output_head.visible = wired
    inner.output.visible = wired
    if wired then
        refresh_option(inner.output.read_level, flywheel.read_level == true, level_signal(flywheel))
        refresh_option(inner.output.read_rpm, flywheel.read_rpm == true, rpm_signal(flywheel))
    end
end

local function opened_flywheel(player)
    local entity = player.opened
    if not (entity and entity.object_name == "LuaEntity" and entity.valid and entity.name == "canus-flywheel") then
        return nil
    end
    return storage.flywheels[entity.unit_number]
end

local function on_opened(event)
    local entity = event.entity
    if entity and entity.valid and entity.name == "canus-flywheel" then
        local player = game.get_player(event.player_index)
        build_panel(player)
        refresh_panel(player, storage.flywheels[entity.unit_number])
    end
end

local function on_closed(event)
    if not (event.entity and event.entity.valid and event.entity.name == "canus-flywheel") then return end
    local frame = game.get_player(event.player_index).gui.relative[PANEL]
    if frame then frame.destroy() end
end

local function on_checked_changed(event)
    local element = event.element
    local action = element.valid and element.tags.flywheel_action
    if not (action == "read_level" or action == "read_rpm") then return end

    local player = game.get_player(event.player_index)
    local flywheel = opened_flywheel(player)
    if not flywheel then return end

    flywheel[action] = element.state
    refresh_panel(player, flywheel)
end

local function on_elem_changed(event)
    local element = event.element
    local action = element.valid and element.tags.flywheel_action
    if not (action == "read_level_signal" or action == "read_rpm_signal") then return end

    local player = game.get_player(event.player_index)
    local flywheel = opened_flywheel(player)
    if not flywheel then return end

    local key = action == "read_level_signal" and "level_signal" or "rpm_signal"
    flywheel[key] = element.elem_value or false               -- false: cleared, outputs nothing
    refresh_panel(player, flywheel)
end

local function recipe_fits(recipe_level, rpm)
    local floors = { 0, LEVEL_TWO_RPM, LEVEL_THREE_RPM }
    if not floors[recipe_level] then return false end

    local lo = floors[recipe_level] - RECIPE_GRACE_RPM
    local hi = floors[recipe_level + 1] and (floors[recipe_level + 1] + RECIPE_GRACE_RPM) or math.huge
    return rpm >= lo and rpm < hi
end

-- one constant combinator slot for a reading
local function output_filter(signal, count)
    return {
        value = { type = signal.type or "item", name = signal.name, quality = signal.quality or "normal" },
        min = count,
    }
end

local function update(event)
    for unit_number, flywheel in pairs(storage.flywheels) do
        local entity = flywheel.entity

        if not entity.valid then
            if flywheel.beacon and flywheel.beacon.valid then flywheel.beacon.destroy() end
            if flywheel.constant_combinator and flywheel.constant_combinator.valid then flywheel.constant_combinator.destroy() end
            storage.flywheels[unit_number] = nil
        else
            local rpm = flywheel.rpm or 0

            if entity.status == defines.entity_status.working then
                rpm = rpm + (MAX_RPM - rpm) * GROWTH_FACTOR

                rpm = math.min(rpm, MAX_RPM)
            else
                rpm = rpm * DECAY_FACTOR

                if rpm < MIN_RPM then
                    rpm = 0
                end
            end

            storage.flywheels[unit_number].rpm = rpm

            local old_level = flywheel.level
            local level = 1

            if rpm >= LEVEL_THREE_RPM then
                level = 3
            elseif rpm >= LEVEL_TWO_RPM then
                level = 2
            end

            if level ~= old_level then
                local modules = flywheel.beacon.get_module_inventory()
                modules.clear()
                modules.insert{ name = "canus-flywheel-level-" .. level }
            end

            storage.flywheels[unit_number].level = level

            local recipe = entity.get_recipe()
            local paused = false
            local pause_reason = nil

            local control = entity.get_control_behavior()
            local circuit_sets_recipe = control ~= nil and control.circuit_set_recipe

            if recipe then
                local family, recipe_level = string.match(recipe.name, "^(.-)%-level%-(%d+)$")

                if family then
                    recipe_level = tonumber(recipe_level)
                    local wanted = family .. "-level-" .. level

                    if circuit_sets_recipe then
                        -- the circuit picks the recipe: accept it within the grace band, pause if it stays wrong
                        if recipe_fits(recipe_level, rpm) then
                            flywheel.mismatch_checks = 0
                        elseif not prototypes.recipe[wanted] then
                            paused = true
                            pause_reason = "no-recipe-at-level"
                        else
                            flywheel.mismatch_checks = (flywheel.mismatch_checks or 0) + 1
                            if flywheel.mismatch_checks >= 2 then
                                paused = true
                                pause_reason = "level-mismatch"
                            end
                        end
                    else
                        -- the Flywheel picks the recipe: always the one for its exact level
                        flywheel.mismatch_checks = 0

                        if recipe_level ~= level then
                            if not prototypes.recipe[wanted] then
                                paused = true
                                pause_reason = "no-recipe-at-level"
                            elseif entity.status ~= defines.entity_status.full_output then
                                entity.set_recipe(wanted)
                            end
                        end
                    end
                end
            end

            if paused and entity.crafting_progress > 0 then
                entity.crafting_progress = 0
            end

            if entity.disabled_by_script ~= paused then
                entity.disabled_by_script = paused
            end

            if flywheel.pause_reason ~= pause_reason then
                flywheel.pause_reason = pause_reason
                entity.custom_status = pause_reason and {
                    diode = defines.entity_status_diode.red,
                    label = {"canus-flywheel-status." .. pause_reason},
                } or nil
            end

            -- additional output: only the readings that are ticked, each on its control signal
            local filters = {}
            local signal = level_signal(flywheel)
            if flywheel.read_level and signal then
                filters[#filters + 1] = output_filter(signal, level)
            end
            signal = rpm_signal(flywheel)
            if flywheel.read_rpm and signal then
                filters[#filters + 1] = output_filter(signal, math.floor(rpm))
            end

            local flywheel_constant_combinator = flywheel.constant_combinator
            local flywheel_constant_combinator_behaviour = flywheel_constant_combinator.get_or_create_control_behavior()
            local section = flywheel_constant_combinator_behaviour.get_section(1) or flywheel_constant_combinator_behaviour.add_section()
            section.filters = filters

            for _, id in pairs({ defines.wire_connector_id.circuit_red, defines.wire_connector_id.circuit_green }) do
                local mine = entity.get_wire_connector(id, true)
                local theirs = flywheel_constant_combinator.get_wire_connector(id, true)

                local wired = false
                for _, c in pairs(mine.connections) do
                    if c.origin == defines.wire_origin.player then
                        wired = true
                        break
                    end
                end

                local linked = mine.is_connected_to(theirs, defines.wire_origin.script)
                if wired and not linked then
                    mine.connect_to(theirs, false, defines.wire_origin.script)
                elseif not wired and linked then
                    mine.disconnect_from(theirs, defines.wire_origin.script)
                end
            end

            visuals.update(entity, rpm, level)

            for _, player in pairs(game.connected_players) do
                if player.opened == entity then
                    refresh_panel(player, flywheel)
                end
            end
        end
    end
end

return {
    init = init,

    on_built = on_built,

    on_opened = on_opened,
    on_closed = on_closed,
    on_checked_changed = on_checked_changed,
    on_elem_changed = on_elem_changed,

    INTERVAL = CHECK_INTERVAL,
    update = update,
    visuals_update = visuals.on_tick,
}