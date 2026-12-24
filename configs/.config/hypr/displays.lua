-- Monitor layouts, for hyprland.lua and the Displays panel of the bar.
--
-- A layout is a list of monitor rules, with `main`, the monitor of workspace 1, beside
-- them. One is saved for each set of monitors that has been connected together, and used
-- whenever exactly those are connected. So a laptop screen that is off beside another
-- monitor comes on when that is unplugged. Other sets get the defaults of hyprland.lua.
--
-- The panel calls these with `hyprctl eval`:
--   displays.apply(layout)   use it now
--   displays.save(layout)    and from now on, with the monitors that are connected

displays = {}

local path = (os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state") .. "/displays.lua"
local defaults = {}
local connected = ""       -- the set that the layout in use is for
local applied = false      -- whether anything but the defaults has been in use

-- The monitors that are plugged in, on or off, by what identifies each: its description,
-- which stays the same on every port, or its port if there is none or two share it.
-- The panel works these out in the same way.
local function plugged()
  local monitors, count, found = hl.get_monitors({ all = true }), {}, {}
  for _, m in ipairs(monitors) do count[m.description] = (count[m.description] or 0) + 1 end
  for _, m in ipairs(monitors) do
    if m.name ~= "FALLBACK" then
      local unique = m.description ~= "" and count[m.description] == 1
      found[unique and "desc:" .. m.description or m.name] = m
    end
  end
  return found
end

local function sorted_keys(t)
  local keys = {}
  for key in pairs(t) do keys[#keys + 1] = key end
  table.sort(keys)
  return keys
end

local function set_name()
  return table.concat(sorted_keys(plugged()), " | ")
end

-- ── Saved layouts ──
local function read_saved()
  local ok, saved = pcall(dofile, path)
  return ok and type(saved) == "table" and saved or {}
end

local function as_lua(value)
  if type(value) == "string" then return string.format("%q", value) end
  if type(value) ~= "table" then return tostring(value) end
  local parts = {}
  for _, item in ipairs(value) do parts[#parts + 1] = "\n    " .. as_lua(item) end
  local named = {}
  for key in pairs(value) do if type(key) == "string" then named[key] = true end end
  for _, key in ipairs(sorted_keys(named)) do parts[#parts + 1] = key .. " = " .. as_lua(value[key]) end
  return "{ " .. table.concat(parts, ", ") .. " }"
end

function displays.save(layout)
  local saved = read_saved()
  saved[set_name()] = layout
  local file = assert(io.open(path .. ".new", "w"))
  file:write("-- Written by the Displays panel of the bar: a layout for each set of monitors.\nreturn {\n")
  for _, name in ipairs(sorted_keys(saved)) do
    file:write(string.format("  [%q] = %s,\n", name, as_lua(saved[name])))
  end
  file:write("}\n")
  file:close()
  assert(os.rename(path .. ".new", path))
end

-- ── Using them ──
local function use(layout)
  local monitors = plugged()
  for _, rule in ipairs(layout) do
    local spec = {}
    for key, value in pairs(rule) do spec[key] = value end
    local source = monitors[rule.mirror]
    spec.mirror = source and source.name or ""     -- without this field it keeps mirroring
    hl.monitor(spec)
  end
  if layout.main then hl.workspace_rule({ workspace = "1", monitor = layout.main }) end
  applied = true
end

function displays.apply(layout)
  use(layout)
  if not layout.main then return end
  -- Workspace 1 moves once the monitors have changed.
  hl.timer(function()
    local main = plugged()[layout.main]
    local first = hl.get_workspace(1)
    if main and main.enabled and not main.is_mirror and first and first.monitor and first.monitor.name ~= main.name then
      hl.dispatch(hl.dsp.workspace.move({ workspace = 1, monitor = main.name }))
    end
  end, { timeout = 500, type = "oneshot" })
end

-- The defaults, written out for each connected monitor.
local function default_layout()
  local layout = { main = defaults.main }
  for id, m in pairs(plugged()) do
    local rule = { transform = 0, disabled = false }
    for _, default in ipairs(defaults) do
      local described = default.output:match("^desc:(.+)")
      if default.output == "" or default.output == m.name
        or (described and m.description:sub(1, #described) == described) then
        for key, value in pairs(default) do rule[key] = value end
      end
    end
    rule.output = id
    layout[#layout + 1] = rule
  end
  return layout
end

-- Turning a monitor off also counts as removing it, but leaves the set as it is.
local function follow()
  local now = set_name()
  if now == connected or now == "" then return end
  connected = now
  local layout = read_saved()[now]
  if layout then displays.apply(layout)
  elseif applied then displays.apply(default_layout()) end
end

-- hyprland.lua calls this with its own monitor rules: general ones first, and `main`.
function displays.setup(rules)
  defaults = rules
  for _, rule in ipairs(rules) do hl.monitor(rule) end
  if rules.main then hl.workspace_rule({ workspace = "1", monitor = rules.main }) end

  connected = set_name()
  local layout = read_saved()[connected]
  if layout then use(layout) end

  for _, event in ipairs({ "monitor.added", "monitor.removed" }) do
    hl.on(event, function() hl.timer(follow, { timeout = 200, type = "oneshot" }) end)
  end
end

return displays
