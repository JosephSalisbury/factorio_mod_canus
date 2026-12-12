-- Flywheel visuals (control stage).
--
-- Draws everything that moves on the Flywheel: the spinning rotor, its recipe-coloured lights, the
-- level lamps, the rotor's shadows and glow, and the smooth slide between levels. It's
-- presentation only: it reads the entity (status, recipe) but never changes it.
--
-- Hook-up (see README.md):
--   local visuals = require("generated.flywheel-visuals")
--   on_init / on_configuration_changed  -> visuals.init()
--   a Flywheel is built                 -> visuals.add(entity)
--   your RPM update (every N ticks)     -> visuals.update(entity, rpm, level)
--   a Flywheel is removed               -> visuals.remove(entity)
--   on_tick                             -> visuals.on_tick()   (only works while a rotor is sliding)
--
-- How it's drawn
--   At rest, the rotor for the current level is one pre-clipped looping animation (the housing in
--   front of it is already cut out), so nothing extra covers neighbouring buildings.
--   While sliding, the rotor is drawn as two free-moving pieces (upper body + cap, lower body band)
--   raised by a target offset, and a copy of the housing's front edge (the "occluder") is drawn on
--   top so the part of the rotor still inside the housing stays hidden. The occluder only exists for
--   the second the slide takes.
--   Render objects in the same layer draw in creation order, so build() creates them bottom-up.

local D = require("generated.flywheel-visuals-data")   -- generated with the sprites
local TINTS = require("scripts.flywheel.recipe-tints")              -- shared with the data stage

local V = {}

local FRAMES = D.frames            -- 32 frames = 45 degrees of rotor turn (the rotor is 8-fold symmetric)
local RISE = D.rise                -- tiles the rotor lifts per level
local LREF = D.lref                -- lift the free-moving layers were rendered at
local STEPS = D.steps              -- shadow frames over the full lift (frame i = lift i / STEPS * 2 * RISE)
local LIGHT_Z = D.light_height     -- height of the rotor glow above the entity centre at level 1

V.SLIDE_TICKS = 60                 -- one second per level change
V.SPEED_PER_RPM = 1 / 1000         -- animation frames per tick per RPM (3500 RPM = 3.5 frames/tick)
V.MAX_SPEED = 6                    -- stay well under the wagon-wheel limit (~16 frames/tick)

-- objects that turn with the rotor, objects that move with the lift, objects tinted by recipe
-- Render layers. Within one layer the game sorts script objects by their target position (the
-- sliding pieces move their target), so stacking order is set with layers, not creation order:
--   object              roof shadow (on the housing, under the rotor)
--   higher-object-under rotor and its lights
--   higher-object-above lamps, slide occluder (the housing's front edge, over the sliding rotor)
--   train-stop-top      shadow and lights on the occluder
local ROTOR_LAYER = "higher-object-under"
local FRONT_LAYER = "higher-object-above"
local TOP_LAYER = "train-stop-top"

local SPINNING = {rotor = true, rotor_tint = true, upper = true, upper_tint = true, lower = true,
                  lower_tint = true, lamp1 = true, lamp2 = true, lamp3 = true}
local LIFTED = {"upper", "upper_tint", "lower", "lower_tint", "lamp1", "lamp2", "lamp3"}
local STEPPED = {"roof", "roof_front", "shadow"}
local TINTED = {"rotor_tint", "upper_tint", "lower_tint", "occluder_tint", "light"}

local function lift_of(level)
  return (level - 1) * RISE
end

local function step_of(lift)
  return math.floor(lift / (2 * RISE) * STEPS + 0.5)
end

local function smooth(t)
  return t * t * (3 - 2 * t)
end

local function primary_tint(entity)
  local recipe = entity.get_recipe()
  local family = recipe and (string.match(recipe.name, "^(.-)%-level%-%d+$") or recipe.name)
  local t = (family and TINTS[family]) or TINTS.default
  return t.primary
end

local function same_colour(a, b)
  return a and b and a.r == b.r and a.g == b.g and a.b == b.b
end

local function is_lit(entity)
  local s = entity.status
  return s == defines.entity_status.working or s == defines.entity_status.low_power
end

-- ------------------------------------------------------------------ drawing

local function draw(st, name, o)
  local e = st.entity
  return rendering.draw_animation{
    animation = name,
    target = {type = "entity", entity = e, offset = o.offset or {0, 0}},
    surface = e.surface,
    render_layer = o.layer or "object",
    animation_speed = o.spin and st.speed or 0,
    animation_offset = o.spin and st.offset or (o.frame or 0),
    tint = o.tint,
    visible = o.visible ~= false,
  }
end

local function sprite(st, name, o)
  local e = st.entity
  return rendering.draw_sprite{
    sprite = name,
    target = e,
    surface = e.surface,
    render_layer = (o and o.layer) or "object",
    tint = o and o.tint,
    visible = not o or o.visible ~= false,
  }
end

local function destroy_objects(st)
  for _, obj in pairs(st.objs) do
    if obj.valid then obj.destroy() end
  end
  st.objs = {}
end

-- Recreate every object for the current state, bottom layer first.
local function build(st)
  destroy_objects(st)
  local o, lift, slide = st.objs, st.lift, st.slide
  local up = {0, -(lift - LREF)}
  local step = step_of(lift)
  local lamps = slide and slide.lamps or st.level

  o.roof = draw(st, "flywheel-roof-shadow", {frame = step})
  if slide then
    if slide.lower then
      o.lower = draw(st, "flywheel-free-lower", {offset = up, spin = true, layer = ROTOR_LAYER})
      o.lower_tint = draw(st, "flywheel-free-lower-tint", {offset = up, spin = true, tint = st.tint,
                                                            visible = st.lit, layer = ROTOR_LAYER})
    end
    o.upper = draw(st, "flywheel-free-upper", {offset = up, spin = true, layer = ROTOR_LAYER})
    o.upper_tint = draw(st, "flywheel-free-upper-tint", {offset = up, spin = true, tint = st.tint,
                                                          visible = st.lit, layer = ROTOR_LAYER})
  else
    o.rotor = draw(st, "flywheel-rotor-" .. st.level, {spin = true, layer = ROTOR_LAYER})
    o.rotor_tint = draw(st, "flywheel-rotor-" .. st.level .. "-tint", {spin = true, tint = st.tint,
                                                                       visible = st.lit, layer = ROTOR_LAYER})
  end
  for j = 1, lamps do
    o["lamp" .. j] = draw(st, "flywheel-lamps-" .. j, {offset = up, spin = true, layer = FRONT_LAYER})
  end
  if slide then
    o.occluder = sprite(st, "flywheel-occluder", {layer = FRONT_LAYER})
    o.roof_front = draw(st, "flywheel-roof-shadow-front", {frame = step, layer = TOP_LAYER})
    o.occluder_tint = sprite(st, "flywheel-occluder-tint", {tint = st.tint, visible = st.lit, layer = TOP_LAYER})
  end
  -- ground shadow (draw_as_shadow in the prototype); "lower-object" keeps it under entities either way
  o.shadow = draw(st, "flywheel-rotor-shadow", {frame = step, layer = "lower-object"})
  o.light = rendering.draw_light{
    sprite = "utility/light_medium",
    target = {type = "entity", entity = st.entity, offset = {0, -(LIGHT_Z + lift)}},
    surface = st.entity.surface,
    color = st.tint,
    scale = 2.2,
    intensity = 0.35,
    minimum_darkness = 0.25,
    visible = st.lit,
  }
end

-- Move the lift-dependent objects to st.lift (every tick while sliding).
local function move(st)
  local o, e, lift = st.objs, st.entity, st.lift
  local target = {type = "entity", entity = e, offset = {0, -(lift - LREF)}}
  for _, key in pairs(LIFTED) do
    local obj = o[key]
    if obj and obj.valid then obj.target = target end
  end
  local step = step_of(lift)
  for _, key in pairs(STEPPED) do
    local obj = o[key]
    if obj and obj.valid then obj.animation_offset = step end
  end
  if o.light and o.light.valid then
    o.light.target = {type = "entity", entity = e, offset = {0, -(LIGHT_Z + lift)}}
  end
end

local function apply_lights(st)
  for _, key in pairs(TINTED) do
    local obj = st.objs[key]
    if obj and obj.valid then
      obj.color = st.tint
      obj.visible = st.lit
    end
  end
end

-- Change the spin speed without the rotor jumping: Factorio shows frame
-- (game.tick * speed + offset) % FRAMES, so keep the current frame and solve for the new offset.
local function set_speed(st, speed)
  if math.abs(speed - st.speed) < 1e-6 then return end
  local tick = game.tick
  local frame = (tick * st.speed + st.offset) % FRAMES
  st.speed = speed
  st.offset = (frame - tick * speed) % FRAMES
  for key, obj in pairs(st.objs) do
    if SPINNING[key] and obj.valid then
      obj.animation_speed = speed
      obj.animation_offset = st.offset
    end
  end
end

local function start_slide(st)
  local to_level = st.level + (st.want > st.level and 1 or -1)
  st.slide = {
    from = st.lift,
    to = lift_of(to_level),
    level = to_level,
    start = game.tick,
    lower = math.max(st.level, to_level) == 3,   -- level 2 <-> 3 shows the lower body band too
    lamps = math.min(st.level, to_level),        -- a lamp lights once the rotor arrives, goes out as it leaves
  }
  storage.flywheel_sliding[st.unit] = true
  build(st)
end

local function finish_slide(st)
  local s = st.slide
  st.level, st.lift, st.slide = s.level, s.to, nil
  storage.flywheel_sliding[st.unit] = nil
  build(st)
  if st.want ~= st.level then start_slide(st) end
end

local function healthy(st)
  for _, obj in pairs(st.objs) do
    if not obj.valid then return false end
  end
  return next(st.objs) ~= nil
end

-- ------------------------------------------------------------------ public API

function V.init()
  storage.flywheel_visuals = storage.flywheel_visuals or {}
  storage.flywheel_sliding = storage.flywheel_sliding or {}
end

-- Start drawing a Flywheel. level (optional) shows it already raised, without sliding.
function V.add(entity, level)
  V.init()
  local unit = entity.unit_number
  local old = storage.flywheel_visuals[unit]
  if old then destroy_objects(old) end
  level = math.max(1, math.min(3, level or 1))
  local st = {
    entity = entity, unit = unit,
    level = level, want = level, lift = lift_of(level), slide = nil,
    speed = 0, offset = 0,
    lit = is_lit(entity), tint = primary_tint(entity),
    objs = {},
  }
  storage.flywheel_visuals[unit] = st
  build(st)
  return st
end

-- Call from your RPM update. level is 1..3; rpm sets the spin speed.
function V.update(entity, rpm, level)
  local st = storage.flywheel_visuals and storage.flywheel_visuals[entity.unit_number]
  if not st then st = V.add(entity) end
  if not healthy(st) then build(st) end

  set_speed(st, math.min(V.MAX_SPEED, math.max(0, rpm or 0) * V.SPEED_PER_RPM))

  local lit, tint = is_lit(entity), primary_tint(entity)
  if lit ~= st.lit or not same_colour(tint, st.tint) then
    st.lit, st.tint = lit, tint
    apply_lights(st)
  end

  st.want = math.max(1, math.min(3, level or 1))
  if not st.slide and st.want ~= st.level then start_slide(st) end
end

function V.remove(entity_or_unit)
  if not storage.flywheel_visuals then return end
  local unit = type(entity_or_unit) == "number" and entity_or_unit or entity_or_unit.unit_number
  local st = storage.flywheel_visuals[unit]
  if st then destroy_objects(st) end
  storage.flywheel_visuals[unit] = nil
  storage.flywheel_sliding[unit] = nil
end

-- Redraw everything (e.g. from on_configuration_changed after the sprites changed).
function V.rebuild_all()
  V.init()
  for unit, st in pairs(storage.flywheel_visuals) do
    if st.entity.valid then build(st) else V.remove(unit) end
  end
end

-- Advance slides. Cheap when nothing is sliding.
function V.on_tick()
  local sliding = storage.flywheel_sliding
  if not (sliding and next(sliding)) then return end
  local tick, done = game.tick, nil
  for unit in pairs(sliding) do
    local st = storage.flywheel_visuals[unit]
    if not (st and st.slide and st.entity.valid) then
      done = done or {}
      done[#done + 1] = {unit = unit}
    else
      local s = st.slide
      local t = math.min(1, (tick - s.start) / V.SLIDE_TICKS)
      st.lift = s.from + (s.to - s.from) * smooth(t)
      if t >= 1 then
        done = done or {}
        done[#done + 1] = {unit = unit, st = st}
      else
        move(st)
      end
    end
  end
  if done then   -- finish outside the loop: finishing can start the next slide (adds a key)
    for _, d in pairs(done) do
      if d.st then
        finish_slide(d.st)
      else
        sliding[d.unit] = nil
        local st = storage.flywheel_visuals[d.unit]
        if st and not st.entity.valid then V.remove(d.unit) end
      end
    end
  end
end

return V
