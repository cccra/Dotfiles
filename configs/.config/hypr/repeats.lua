-- Keys that repeat while they are held, for hl.bind's place:
--
--   repeats.bind(keys, action, options)
--
-- The action is told whether the key is held: false when it goes down, true each time it
-- repeats.
--
-- The newest key repeats until it comes up, as it does when you type. Hyprland's own
-- `repeating` stops at any key that moves, so going straight from one key to another, with the
-- first still coming up as the second goes down, would leave the second at a single step.

repeats = {}

local delay, interval   -- ms before the first repeat, and between the rest
local newest            -- the keycode that went down last
local press = 0         -- counts, so that a timer knows whether its press still matters

-- `delay` is in ms, and `rate` in repeats a second.
function repeats.setup(options)
  delay, interval = options.delay, math.floor(1000 / options.rate)

  -- This comes before the key's bind runs.
  hl.on("input.keyboard.key", function(code, _, state)
    if state == 1 then
      newest = code
      press = press + 1
    end
  end)
end

function repeats.bind(keys, action, options)
  hl.bind(keys, function()
    local code, this = newest, press
    local function again()
      if this ~= press or not hl.is_key_down(code) then return end
      action(true)
      hl.timer(again, { timeout = interval, type = "oneshot" })
    end
    action(false)
    hl.timer(again, { timeout = delay, type = "oneshot" })
  end, options)
end

return repeats
