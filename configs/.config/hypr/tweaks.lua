-- How the desktop looks: gaps, corners, borders, shadows, transparency, blur, glass and animations,
-- for hyprland.lua and the UI tweaks panel of the bar.
--
-- The defaults are in hyprland.lua. What is changed in the panel or with the keys is saved
-- and comes on top of them. There is one set for light and dark, and `drawn`
-- works out the opacities that make the two look alike.
--
-- The panel calls these with `hyprctl eval`:
--   tweaks.set({ gaps_in = 4 })   change some, from now on
--   tweaks.reset()                back to the defaults
--   tweaks.saver(true)            in power saver mode, or false: out of it
--   tweaks.in_sight("eDP-1", true, false, false)   whether any glass of the bar shows there, any of
--                                 it over windows, and panels
--   tweaks.bar_slides(200)        the bar slides over windows, for this many ms
-- And `setbg` does:
--   tweaks.wallpaper_fades(400)   the wallpaper changes, for this many ms

tweaks = {}

local state = os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state"
local path = state .. "/tweaks.lua"
local defaults, theme, saved = {}, {}, {}

-- Keys switch these off, each on its own: until they are switched on again or changed. What
-- they are set to is kept meanwhile.
local off = {}
local switch_of = {
  gaps_in = "gaps", gaps_out = "gaps",
  rounding = "corners",
  border_size = "borders",
  active_opacity = "opacity", inactive_opacity = "opacity",
}

-- These are off in power saver mode, whatever is set. Blur and glass are drawn again whenever
-- something moves behind them, and animations draw the screen many times over.
local costly = { blur = true, glass = true, animations = true }
local saver = false

-- ── What counts ──
local function get(name)
  if saved[name] ~= nil then return saved[name] end
  return defaults[name]
end

-- What is in use right now, by windows and by the bar and its panels.
function tweaks.used(name)
  if saver and costly[name] then return false end
  local switch = switch_of[name]
  if switch and off[switch] then return switch == "opacity" and 1 or 0 end
  return get(name)
end
local used = tweaks.used

-- An opacity as it is drawn. The eye goes by how much of the contrast behind a window is left,
-- and a light background washes out far more of that than a dark one of the same opacity. So
-- light gets a lower one. Theme.qml of Quickshell does the same for the bar and its panels.
local function drawn(name)
  return theme.name == "light" and used(name) ^ get("light_match") or used(name)
end

local function save()
  local names = {}
  for name in pairs(saved) do names[#names + 1] = name end
  table.sort(names)
  local file = assert(io.open(path .. ".new", "w"))
  file:write("-- Written by hypr/tweaks.lua: what differs from the defaults.\nreturn {\n")
  for _, name in ipairs(names) do file:write(string.format("  [%q] = %s,\n", name, tostring(saved[name]))) end
  names = {}
  for switch in pairs(off) do names[#names + 1] = switch .. " = true" end
  table.sort(names)
  if #names > 0 then file:write("  off = { " .. table.concat(names, ", ") .. " },   -- with the keys\n") end
  file:write("}\n")
  file:close()
  assert(os.rename(path .. ".new", path))
end

-- For services/Tweaks.qml of Quickshell. Written in place, so that its watch on the file
-- keeps working.
local shown = {
  "gaps_in", "gaps_out", "rounding", "border_size",
  "shadow", "shadow_size", "shadow_strength", "shadow_drop",
  "active_opacity", "inactive_opacity", "panel_opacity", "bar_opacity",
  "light_match", "solid_text", "text_contrast",
  "blur", "blur_size", "blur_passes", "glass", "lens_bend", "lens_reach", "lens_rainbow",
  "shine_top", "shine_glow", "shine_rim",
  "animations", "animation_speed",
}
local function show()
  local lines = {}
  for _, name in ipairs(shown) do lines[#lines + 1] = string.format('  "%s": %s', name, tostring(used(name))) end
  lines[#lines + 1] = '  "saver": ' .. tostring(saver)
  lines[#lines + 1] = '  "glass_ready": ' .. tostring(hl.plugin.hyprglass ~= nil)
  lines[#lines + 1] = '  "solid_ready": ' .. tostring(hl.plugin.darkwindow ~= nil)
  lines[#lines + 1] = '  "changed": ' .. tostring(next(saved) ~= nil or next(off) ~= nil)
  local file = io.open(state .. "/tweaks.json", "w")
  if not file then return end
  file:write("{\n" .. table.concat(lines, ",\n") .. "\n}\n")
  file:close()
end

-- The bar lines up with the outer gaps. A run of changes tells it once, at the end.
local told = 0
local function tell_bar()
  told = told + 1
  local this = told
  hl.timer(function()
    if this == told then hl.exec_cmd("qs ipc call bar gaps") end
  end, { timeout = 150, type = "oneshot" })
end

-- ── Animations ──
local animations, springs = {}, {}

-- `speed` is how long one takes, in tenths of a second, and Hyprland allows up to 100.
local function animate(spec)
  local paced = {}
  for field, value in pairs(spec) do paced[field] = value end
  paced.speed = math.min(100, spec.speed / get("animation_speed"))
  hl.animation(paced)
end

-- A spring has no length to divide. It runs its course in half the time with four times the
-- stiffness and twice the damping. The name stays, and what is moving on it changes pace.
local function wind(name, spring)
  local pace = get("animation_speed")
  hl.curve(name, {
    type      = "spring",
    mass      = 1,
    stiffness = math.max(1, spring.stiffness * pace ^ 2),
    damping   = math.max(1, spring.damping * pace),
  })
end

-- A spring for tweaks.animation, at that speed. It takes about 5 / `quickness` seconds to get
-- within a twentieth of where it is going. `damping` is 1 for one that settles without
-- going past it, and less for one that bounces.
function tweaks.spring(name, quickness, damping)
  springs[name] = { stiffness = quickness ^ 2, damping = 2 * damping * quickness }
  wind(name, springs[name])
end

-- hl.animation, at the speed that is set in the panel.
function tweaks.animation(spec)
  local at = #animations + 1
  for i, other in ipairs(animations) do
    if other.leaf == spec.leaf then at = i end
  end
  animations[at] = spec
  animate(spec)
end

-- How long something of this many ms takes at that speed.
function tweaks.time(ms)
  return math.max(1, math.floor(ms / get("animation_speed") + 0.5))
end

-- ── Solid text ──
-- Opacity counts for whole windows, text and all. With the Hypr-DarkWindow plugin, the shader
-- in solid-text.glsl limits it to what has the background colour of the theme.
local rules, rules_in_use = {}, nil

local function solid_text()
  return hl.plugin.darkwindow ~= nil and used("solid_text") and theme.background ~= nil
end

local function channels(colour)
  return { (colour >> 16 & 255) / 255, (colour >> 8 & 255) / 255, (colour & 255) / 255 }
end

-- Windows with these titles show a chessboard in the colours of the theme. They have a shader of
-- their own, solid-pieces.glsl, which tells pieces from squares by their colours.
local chessboards = ".*lichess\\.org.*"

local function board_colours()
  if not (theme.squares and theme.pieces and #theme.pieces == 4) then return nil end
  local colours = {}
  for i = 1, 4 do
    colours["piece" .. i], colours["square" .. i] = channels(theme.pieces[i]), channels(theme.squares[i])
  end
  return colours
end

-- A rule cannot be changed, only switched on and off, so there is a pair for each background and
-- each tenth of opacity that has been in use: one for all windows, and one after it, which
-- overrides that, for chessboards.
local function solid_rules(least)
  local name = string.format("solid-text-%06x-%d", theme.background, least)
  if rules[name] then return rules[name], false end
  local function shade(of, match, shader, colours)
    colours.background, colours.least = channels(theme.background), least / 10
    match.fullscreen = false
    return hl.window_rule({
      name = name .. of,
      match = match,
      ["darkwindow:shade"] = hl.plugin.darkwindow.build_rule_effect({ shader = shader, args = colours }),
    })
  end
  local pair = { shade("", { class = ".*" }, "solid-text", {}) }
  local board = board_colours()
  if board then pair[2] = shade("-pieces", { title = chessboards }, "solid-pieces", board) end
  rules[name] = pair
  return pair, true
end

local function enable(pair, on)
  for _, rule in ipairs(pair) do rule:set_enabled(on) end
end

-- Programs take the colours of the other theme one by one, and until one has, its background is
-- not the theme's: the shader would draw all of it solid. So during a switch between light and
-- dark there is no shader, and the opacity counts for whole windows.
local switching, waits = false, 0

local function apply_solid_text()
  local pair, new
  if solid_text() and not switching then
    local least = math.min(drawn("active_opacity"), drawn("inactive_opacity"))
    pair, new = solid_rules(math.max(1, math.floor(least * 10 + 0.001)))
    if not new and pair ~= rules_in_use then enable(pair, true) end
  end
  if rules_in_use and rules_in_use ~= pair then enable(rules_in_use, false) end
  rules_in_use = pair
end

-- Only the last call counts.
local function end_switch_in(ms)
  waits = waits + 1
  local this = waits
  hl.timer(function()
    if this ~= waits then return end
    switching = false
    apply_solid_text()
  end, { timeout = ms, type = "oneshot" })
end

-- ── Contrast of text ──
-- Relative luminance, and the contrast between two of them, as WCAG has them.
local function luminance(colour)
  local parts = {}
  for i, part in ipairs(colour) do
    parts[i] = part <= 0.04045 and part / 12.92 or ((part + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * parts[1] + 0.7152 * parts[2] + 0.0722 * parts[3]
end

local function contrast(a, b)
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
end

local function mix(a, b, part)
  return { a[1] + (b[1] - a[1]) * part, a[2] + (b[2] - a[2]) * part, a[3] + (b[3] - a[3]) * part }
end

-- The glass lays some of the background colour over what is behind, only where it is too light
-- or too dark for text. It knows nothing of the window that is drawn over it, which does most
-- of that already. So this works out the last grey behind a window of this opacity on which
-- text is readable, as a contrast with white in dark and with black in light. 0 is any grey.
local function glass_contrast(opacity, solid)
  local wanted = get("text_contrast")
  if wanted == 0 or not theme.background then return 0 end
  local text, background = channels(theme.text), channels(theme.background)
  local light = theme.name == "light"
  local function grey(far)                  -- 0 is the end like the background, and 1 the other
    local value = light and 1 - far or far
    return { value, value, value }
  end
  local function readable(far)
    local behind = grey(far)
    local shown = solid and text or mix(behind, text, opacity)
    return contrast(luminance(shown), luminance(mix(behind, background, opacity))) >= wanted
  end
  if readable(1) then return 0 end
  local near, far = 0, 1
  for _ = 1, 12 do
    local middle = (near + far) / 2
    if readable(middle) then near = middle else far = middle end
  end
  return contrast(light and 0 or 1, luminance(grey(near)))
end

-- ── Glass ──
-- It bends what is behind windows, the bar and its panels. The plugin for it is missing here
-- until it is installed, and while it does not fit this version of Hyprland. What is not set
-- in the panel is in hyprland.lua.

-- How far its blur spreads, in pixels, when it is strong. It blurs five times over, and never
-- looks further than 16 pixels.
local function glass_spread(strength)
  local weights, squares = 1, 0
  for step = 1, 8 do
    local weight = 2 * math.exp(-step ^ 2 / (8 * strength ^ 2))
    weights, squares = weights + weight, squares + weight * step ^ 2
  end
  return 2 * math.sqrt(5 * squares / weights)
end

-- Things with glass have its blur instead of Hyprland's. This is how strong that has to be to
-- look the same at the size and passes that are set. It gets no blurrier than 20 pixels.
local function glass_blur()
  if not used("blur") then return 0 end
  local spread = math.sqrt(5 / 18 * (4 ^ get("blur_passes") - 1) * (get("blur_size") ^ 2 + 1))
  local strength = spread / (4 * math.sqrt(5))
  if strength > 4 / 3 then
    strength = 4 / 3
    while strength < 4 and glass_spread(strength) < spread do strength = strength + 0.02 end
  end
  return strength
end

-- The glass keeps what it has blurred until something moves behind it. After a change of the
-- blur, it does so afresh for a moment.
local blurred, changes = nil, 0
local function blur_afresh(strength)
  if strength == blurred then return end
  local first = blurred == nil
  blurred = strength
  if first then return end
  local function afresh(now)
    if not hl.plugin.hyprglass then return end
    hl.plugin.hyprglass.config({ windows = { background_cache = not now }, layers = { force_live_resample = now } })
  end
  changes = changes + 1
  local this = changes
  afresh(true)
  hl.timer(function()
    if this == changes then afresh(false) end
  end, { timeout = 300, type = "oneshot" })
end

-- Quickshell tells what of its glass is in sight on each monitor, since the plugin would work out all
-- of it again whenever anything below it moves, a hidden bar's too. Until it has told, all may be.
--
-- To the plugin, "below" includes all of a window that touches the bar. With only the wallpaper
-- behind it, the bar takes no more from such a window than a little colour along its edge. So then
-- its glass follows what is drawn there at a slow pace, which saves about 7 W while something
-- plays. Windows and workspaces that move are followed at every frame, whatever the pace.
--
-- The window for panels covers the monitor. With nothing on it, it has no glass: in "region" mode
-- the plugin passes over a window that asks for no blur. The others have a mode of their own.
local sight = {}
local function in_sight(what)
  if next(sight) == nil then return true end
  for _, now in pairs(sight) do
    if now[what] then return true end
  end
  return false
end
local fades = 0                                  -- the wallpaper is changing, this many times over
local function layers_in_sight()
  return {
    mask_mode         = in_sight("panels") and "contour" or "region",
    live_resample     = in_sight("any"),
    live_resample_fps = (in_sight("over") or fades > 0) and 30 or 2,
  }
end
local looks = 0
function tweaks.in_sight(monitor, any, over, panels)
  local had_any, had_panels = in_sight("any"), in_sight("panels")
  sight[monitor] = { any = any, over = over, panels = panels }
  if not hl.plugin.hyprglass then return end
  local layers = layers_in_sight()
  -- What comes into sight has an old picture of what is behind it, so it takes a new one.
  local comes = in_sight("any") and not had_any or in_sight("panels") and not had_panels
  if comes then layers.force_live_resample = true end
  hl.plugin.hyprglass.config({ layers = layers })
  if not comes then return end
  looks = looks + 1
  local this = looks
  hl.timer(function()
    if this == looks then hl.plugin.hyprglass.config({ layers = { force_live_resample = false } }) end
  end, { timeout = 60, type = "oneshot" })
end

function tweaks.wallpaper_fades(ms)
  if not hl.plugin.hyprglass then return end
  local function step(by)
    fades = fades + by
    hl.plugin.hyprglass.config({ layers = layers_in_sight() })
  end
  step(1)
  hl.timer(function() step(-1) end, { timeout = math.floor(ms) + 500, type = "oneshot" })     -- it takes a moment to start
end

-- The plugin takes whatever is drawn near a window for something behind it, also the bar that
-- comes out over it. The glass of windows can keep what it has for as long as that takes.
local slides = 0
function tweaks.bar_slides(ms)
  if not hl.plugin.hyprglass then return end
  slides = slides + 1
  local this = slides
  hl.plugin.hyprglass.config({ windows = { live_resample = false } })
  hl.timer(function()
    if this == slides then hl.plugin.hyprglass.config({ windows = { live_resample = true } }) end
  end, { timeout = ms, type = "oneshot" })
end

-- Edges are a share of the shorter side of a window, and bend by a share of their own width.
-- So a small window looks like a large one from further away.
--
-- The plugin scales the width of an edge by itself, but bends everything equally far. It takes
-- another distance from a preset, which a window has by its tag. Presets cannot change while
-- it runs, so there is one for each tenth more bending, whatever that comes from. 1 is 50 pixels.
local least_bend, bends = 0.02, 80
local function bend_step(strength)
  if strength < least_bend then return 0 end
  return math.min(bends, 1 + math.floor(math.log(strength / least_bend) / math.log(1.1) + 0.5))
end

-- The plugin smooths the outline of a window by drawing its last row of pixels at half strength,
-- along straight sides too. What is behind would show through there, unbent, as a line between
-- windows that touch. At twice the strength, which it cuts off at full, the sides are whole and
-- round corners are still smooth.
local whole_sides = 2
local function make_bends()
  for step = 0, bends do
    hl.plugin.hyprglass.preset("bend-" .. step, {
      edge_thickness_px   = 0,                            -- the share counts
      refraction_strength = step > 0 and least_bend * 1.1 ^ (step - 1) or 0,
      glass_opacity       = whole_sides,
    })
  end
end

-- The bending fades out inwards, and ends at this many times what the plugin calls the width of
-- an edge (its refraction_spread is 0). What is set is how far that is on the way to the middle.
-- At 100% the sides would meet there. The slider ends at 90%, so a strip always stays calm.
local edge_reach = 3
-- How wide the edge is of something with this shorter side, as the plugin has it.
local function edge_of(side) return get("lens_reach") / 100 * side / 2 / edge_reach end
local function bend_of(edge) return get("lens_bend") * edge / 50 end

local tag_start = "hyprglass_preset_bend-"
local function fit_window(window)
  local side = math.min(window.size.x, window.size.y)
  local wanted = tag_start .. bend_step(bend_of(edge_of(side)))
  local has = false
  for _, tag in ipairs(window.tags) do
    if tag == wanted then has = true
    elseif tag:sub(1, #tag_start) == tag_start then
      hl.dispatch(hl.dsp.window.tag({ tag = "-" .. tag, window = window }))
    end
  end
  if not has then hl.dispatch(hl.dsp.window.tag({ tag = "+" .. wanted, window = window })) end
end
local function fit_windows()
  for _, window in ipairs(hl.get_windows()) do fit_window(window) end
end

-- Hyprland does not tell when a window changes size, so this looks a few times a second while
-- there is glass. Only a window that has changed takes any work.
local fitting = nil
local function keep_fitting()
  local wanted = hl.plugin.hyprglass ~= nil and used("glass")
  if wanted then fit_windows() end
  if wanted and not fitting then
    fitting = hl.timer(fit_windows, { timeout = 200, type = "repeat" })
  elseif fitting then
    fitting:set_enabled(wanted)
  end
end

-- The panels and notifications are drawn on one surface, so they share an edge: that of
-- something with this shorter side, in pixels. Panels are larger, and a notification smaller.
local panel_side = 220
-- The bending of this one also ends 90% of the way to the middle of a small notification, which
-- is 70 pixels high.
local panel_edge_most = 10.5

-- How wide the edges of the bar, its tooltips and the volume and brightness readout are, in
-- pixels: a share of something that thin would not be seen.
local bar_edge = 3

-- How bright what is behind gets in light, where text is dark. Unlike a tint, this keeps its
-- contrast, so it looks no less see-through.
local light_brightness = 1.1
local function brightness() return theme.name == "light" and light_brightness or 1 end

-- The light on the edges. All of it is behind the window, which hides most of it, and what the
-- plugin has as full strength for the first two cannot be seen there. So they go further.
local top_most, glow_most = 10, 5

-- What it looks like with an edge of this many pixels, behind something of this opacity. Other
-- than its brightness, and where text would be hard to read, what is behind keeps its colours:
-- the opacities set how much shows.
local function lens(edge, opacity, solid)
  return {
    edge_thickness_px   = edge,
    refraction_strength = bend_of(edge),
    tint_color          = 0x00000000,
    brightness          = brightness(),
    contrast            = 1,
    adaptive_mode       = "local",
    adaptive_contrast   = glass_contrast(opacity, solid),
    adaptive_color      = (theme.background or 0) << 8 | 0xff,
    text_color          = theme.name == "light" and 0x000000ff or 0xffffffff,
  }
end

-- Where the glass of the bar and its panels ends: it follows how solid what they draw is. Their
-- corners are smooth, so the pixels on the edge are only partly covered. With glass in full
-- there, its light would show as jagged, light grey dots. So it comes in from this share of the
-- opacity of the most see-through of them, and is all there just short of that opacity.
local cut = 0.6
local function edge_cut()
  local least = math.min(drawn("bar_opacity"), drawn("panel_opacity"))
  return { from = least * cut, over = least * (0.98 - cut) }
end

local function apply_glass()
  if not hl.plugin.hyprglass then return end
  local blur = glass_blur()
  -- Windows and panels share one set, which goes by the most see-through of them.
  local least = math.min(drawn("panel_opacity"), drawn("active_opacity"), drawn("inactive_opacity"))
  -- The share is for windows, whose presets have no edge in pixels. That is for the panels.
  local rest = lens(math.min(edge_of(panel_side), panel_edge_most), least, solid_text())
  rest.edge_thickness = edge_of(1)
  local edge = edge_cut()
  local seen = layers_in_sight()
  hl.plugin.hyprglass.config({
    enabled              = used("glass"),                 -- windows
    layers               = {                              -- the bar and its panels, listed in hyprland.lua
      enabled        = used("glass"),
      mask_threshold = edge.from,
      mask_feather   = edge.over,
      mask_mode      = seen.mask_mode,
      live_resample  = seen.live_resample,
      live_resample_fps = seen.live_resample_fps,
    },
    blur_strength        = blur,
    blur_iterations      = 5,
    chromatic_aberration = get("lens_rainbow"),
    specular_strength    = get("shine_top") * top_most,
    fresnel_strength     = get("shine_glow") * glow_most,
    bevel_strength       = get("shine_rim"),
    -- The plugin can change two sets of values while it runs, meant for dark and for light.
    -- Here "light" is for the bar and the small things by it, and "dark" for the rest, whatever the theme.
    default_theme        = "dark",
    dark                 = rest,
    light                = lens(bar_edge, drawn("bar_opacity"), true),
  })
  blur_afresh(blur)
end

-- ── Using them ──
local function apply()
  hl.config({
    general = {
      gaps_in     = used("gaps_in"),
      gaps_out    = used("gaps_out"),
      border_size = used("border_size"),
    },
    decoration = {
      rounding         = used("rounding"),
      active_opacity   = drawn("active_opacity"),
      inactive_opacity = drawn("inactive_opacity"),
      -- Without one it stays on, for the glass, and cannot be seen.
      shadow = {
        range  = used("shadow") and get("shadow_size") or 0,
        offset = { 0, get("shadow_drop") },
        color  = string.format("rgba(000000%02x)", used("shadow") and math.floor(get("shadow_strength") * 255 + 0.5) or 0),
      },
      blur = {
        enabled    = used("blur"),
        size       = get("blur_size"),
        passes     = get("blur_passes"),
        brightness = brightness(),
      },
    },
    animations = { enabled = used("animations") },
  })
  for name, spring in pairs(springs) do wind(name, spring) end
  for _, spec in ipairs(animations) do animate(spec) end
  apply_solid_text()
  apply_glass()
  keep_fitting()
  show()
end

function tweaks.set(changes)
  local gaps = false
  for name, value in pairs(changes) do
    if value == defaults[name] then value = nil end     -- not a change any more
    saved[name] = value
    local switch = switch_of[name]
    if switch then off[switch] = nil end                -- adjusting implies you want to see it
    gaps = gaps or switch == "gaps"
  end
  apply()
  if gaps then tell_bar() end
  save()
end

function tweaks.reset()
  saved = {}
  off = {}
  apply()
  tell_bar()
  save()
end

-- For the keys: more or less of something, and "gaps", "corners", "borders" or
-- "opacity" on or off.
function tweaks.step(name, delta)
  tweaks.set({ [name] = math.max(0, get(name) + delta) })
end

function tweaks.toggle(switch)
  off[switch] = not off[switch] or nil
  apply()
  if switch == "gaps" then tell_bar() end
  save()
end

-- Quickshell calls this when the power mode changes, and again after the config has loaded,
-- which ends it here.
function tweaks.saver(now)
  saver = now
  apply()
end

-- hyprland.lua calls this at the start of a switch between light and dark.
function tweaks.use_theme(now)
  if now.background ~= theme.background then
    switching = true
    end_switch_in(10000)     -- in case `theme` never gets to the end
  end
  theme = now
  apply()
end

-- And this once every program has been told. Spotify looks for new colours once a second.
function tweaks.theme_settled()
  if switching then end_switch_in(1200) end
end

-- Light and dark used to have opacities of their own, saved as "dark.active_opacity". Those
-- of the theme in use become the ones for both.
local function share_opacities()
  local old, found = saved, false
  saved = {}
  for name, value in pairs(old) do
    local set, shared = name:match("^(%a+)%.(.+)$")
    if not set then saved[name] = value
    elseif set == theme.name and value ~= defaults[shared] then saved[shared] = value end
    found = found or set ~= nil
  end
  if found then save() end
end

-- The edges used to be saved as "lens_width", in % of the shorter side of a window and by the
-- width that the plugin has for them.
local function convert_edge()
  if not saved.lens_width then return end
  saved.lens_reach = saved.lens_width * 2 * edge_reach
  saved.lens_width = nil
  save()
end

-- hyprland.lua calls this with its own values, and the theme in use.
function tweaks.setup(values, now)
  defaults, theme, animations, springs = values, now, {}, {}
  rules, rules_in_use, fitting = {}, nil, nil
  switching, waits = false, waits + 1
  if hl.plugin.darkwindow then
    for _, name in ipairs({ "solid-text", "solid-pieces" }) do
      hl.plugin.darkwindow.load_shader(name, { path = name .. ".glsl", introduces_transparency = true })
    end
  end
  local ok, read = pcall(dofile, path)
  saved = ok and type(read) == "table" and read or {}
  off, saved.off = saved.off or {}, nil
  share_opacities()
  convert_edge()
  if hl.plugin.hyprglass then
    make_bends()
    hl.on("window.open", function(window)
      if used("glass") then fit_window(window) end
    end)
  end
  apply()
end

return tweaks
