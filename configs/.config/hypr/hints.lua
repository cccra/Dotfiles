-- Hints: hold Super, and the bar shows what the keys do with it. Shift and Alt narrow them to
-- the binds that have them too, and any other key, or the pointer, puts them away.
--
-- This only follows which modifiers are held, and says so in an event of Hyprland:
--   hints:64   show the binds with these modifiers, a sum as in `hyprctl binds`
--   hints:0    put them away
-- The bar draws them: services/Hints.qml of Quickshell. In a submap, such as the resize mode,
-- it shows the keys of that without being told here.

hints = {}

local SUPER = 64
local modifiers = {   -- by keycode, for the left and the right one
  [50] = 1, [62] = 1,           -- Shift
  [37] = 4, [105] = 4,          -- Ctrl
  [64] = 8,                     -- Alt. The right one is AltGr, which binds don't use
  [133] = SUPER, [134] = SUPER,
}

local down = {}       -- the keys of these that are held
local press = 0       -- counts, so that a timer knows whether its press still matters
local shown = false

local function held()
  local sum = 0
  for code in pairs(down) do sum = sum | modifiers[code] end
  return sum
end

local function tell(sum)
  hl.dispatch(hl.dsp.event("hints:" .. sum))
end

-- Super did something, or came up. They stay away until it is pressed again.
function hints.done()
  press = press + 1
  if shown then
    shown = false
    tell(0)
  end
end

-- `after` is how long Super has to be held, in ms: longer than it is while using a bind that
-- you know.
function hints.setup(options)
  hl.on("input.keyboard.key", function(code, _, state)
    local modifier, pressed = modifiers[code], state == 1
    if not modifier then
      if pressed then hints.done() end
      return
    end
    down[code] = pressed or nil

    if modifier == SUPER and pressed then
      press = press + 1
      local this = press
      hl.timer(function()
        if this ~= press then return end
        shown = true
        tell(held())
      end, { timeout = options.after, type = "oneshot" })
    elseif held() & SUPER == 0 then
      hints.done()
    elseif shown then
      tell(held())
    end
  end)

  -- Hyprland tells of keys but not of the pointer, so its binds with Super are bound once
  -- more. Both run.
  for _, button in ipairs({ "mouse:272", "mouse:273", "mouse_down", "mouse_up" }) do
    hl.bind("SUPER + " .. button, hints.done, { non_consuming = true })
  end
end

return hints
