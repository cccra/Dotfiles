-- How the desktop looks: gaps, corners, borders, transparency, blur, glass and animations,
-- for hyprland.lua and the UI tweaks panel of the bar.
--
-- The defaults are in hyprland.lua. What is changed in the panel, or with the keys for the
-- gaps, is saved and comes on top of them. All of it is the same in light and in dark.
--
-- The panel calls these with `hyprctl eval`:
--   tweaks.set({ gaps_in = 4 })   change some, from now on
--   tweaks.reset()                back to the defaults
--   tweaks.saver(true)            in power saver mode, or false: out of it

tweaks = {}

local state = os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state"
local path = state .. "/tweaks.lua"
local defaults, theme, saved = {}, {}, {}

-- Keys switch these off for a while: until they are changed, or the config loads again.
local on = {}
local switch_of = {
  gaps_in = "gaps", gaps_out = "gaps", rounding = "gaps",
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

-- What is in use right now.
function tweaks.used(name)
  if saver and costly[name] then return false end
  return get(name)
end
local used = tweaks.used

local function save()
  local names = {}
  for name in pairs(saved) do names[#names + 1] = name end
  table.sort(names)
  local file = assert(io.open(path .. ".new", "w"))
  file:write("-- Written by the UI tweaks panel of the bar: what differs from the defaults.\nreturn {\n")
  for _, name in ipairs(names) do file:write(string.format("  [%q] = %s,\n", name, tostring(saved[name]))) end
  file:write("}\n")
  file:close()
  assert(os.rename(path .. ".new", path))
end

-- For services/Tweaks.qml of Quickshell. Written in place, so that its watch on the file
-- keeps working.
local shown = {
  "gaps_in", "gaps_out", "rounding", "border_size",
  "active_opacity", "inactive_opacity", "panel_opacity", "bar_opacity",
  "blur", "blur_size", "blur_passes", "glass", "lens_bend", "lens_edge", "lens_rainbow",
  "animations", "animation_speed",
}
local function show()
  local lines = {}
  for _, name in ipairs(shown) do lines[#lines + 1] = string.format('  "%s": %s', name, tostring(used(name))) end
  lines[#lines + 1] = '  "saver": ' .. tostring(saver)
  lines[#lines + 1] = '  "glass_ready": ' .. tostring(hl.plugin.hyprglass ~= nil)
  lines[#lines + 1] = '  "changed": ' .. tostring(next(saved) ~= nil)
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
local animations = {}

-- `speed` is how long one takes, in tenths of a second, and Hyprland allows up to 100.
local function animate(spec)
  local paced = {}
  for field, value in pairs(spec) do paced[field] = value end
  paced.speed = math.min(100, spec.speed / get("animation_speed"))
  hl.animation(paced)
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

-- How wide the edges of the bar are, in pixels: it is too thin for what is set for the rest.
local bar_edge = 3

-- The colours of glass in each theme.
local glass_colours = {
  dark  = { tint_color = 0x1a1a1a4a, brightness = 1.1, contrast = 0.9 },
  light = { tint_color = 0xffffff6a, brightness = 0.8, contrast = 1 },
}

-- What it looks like with an edge of this many pixels. The bending is a share of that.
local function lens(edge)
  local values = { edge_thickness_px = edge, refraction_strength = get("lens_bend") * edge / 50 }   -- 1 is 50 pixels
  for name, value in pairs(glass_colours[theme.name]) do values[name] = value end
  return values
end

local function apply_glass()
  if not hl.plugin.hyprglass then return end
  local blur = glass_blur()
  hl.plugin.hyprglass.config({
    enabled              = used("glass"),                 -- windows
    layers               = { enabled = used("glass") },   -- the bar and its panels, listed in hyprland.lua
    blur_strength        = blur,
    blur_iterations      = 5,
    chromatic_aberration = get("lens_rainbow"),
    -- The plugin can change two sets of values while it runs, meant for dark and for light.
    -- Here "light" is for the bar and "dark" for the rest, both in the colours of the theme.
    default_theme        = "dark",
    dark                 = lens(get("lens_edge")),
    light                = lens(bar_edge),
  })
  blur_afresh(blur)
end

-- ── Using them ──
local function apply()
  hl.config({
    general = {
      gaps_in         = on.gaps and get("gaps_in") or 0,
      gaps_out        = on.gaps and get("gaps_out") or 0,
      gaps_workspaces = on.gaps and get("gaps_workspaces") or 0,
      border_size     = on.borders and get("border_size") or 0,
    },
    decoration = {
      rounding         = on.gaps and get("rounding") or 0,
      active_opacity   = on.opacity and get("active_opacity") or 1.0,
      inactive_opacity = on.opacity and get("inactive_opacity") or 1.0,
      blur = {
        enabled = used("blur"),
        size    = get("blur_size"),
        passes  = get("blur_passes"),
      },
    },
    animations = { enabled = used("animations") },
  })
  for _, spec in ipairs(animations) do animate(spec) end
  apply_glass()
  show()
end

function tweaks.set(changes)
  local gaps = false
  for name, value in pairs(changes) do
    if value == defaults[name] then value = nil end     -- not a change any more
    saved[name] = value
    local switch = switch_of[name]
    if switch then on[switch] = true end                -- adjusting implies you want to see it
    gaps = gaps or switch == "gaps"
  end
  apply()
  if gaps then tell_bar() end
  save()
end

function tweaks.reset()
  saved = {}
  on = { gaps = true, borders = true, opacity = true }
  apply()
  tell_bar()
  save()
end

-- For the keys: more or less of something, and "gaps", "borders" or "opacity" on or off.
function tweaks.step(name, delta)
  tweaks.set({ [name] = math.max(0, get(name) + delta) })
end

function tweaks.toggle(switch)
  on[switch] = not on[switch]
  apply()
  if switch == "gaps" then tell_bar() end
end

-- Quickshell calls this when the power mode changes, and again after the config has loaded,
-- which ends it here.
function tweaks.saver(now)
  saver = now
  apply()
end

-- hyprland.lua calls this after a switch between light and dark.
function tweaks.use_theme(now)
  theme = now
  apply()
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

-- hyprland.lua calls this with its own values, and the theme in use.
function tweaks.setup(values, now)
  defaults, theme, animations = values, now, {}
  on = { gaps = true, borders = true, opacity = true }
  local ok, read = pcall(dofile, path)
  saved = ok and type(read) == "table" and read or {}
  share_opacities()
  apply()
end

return tweaks
