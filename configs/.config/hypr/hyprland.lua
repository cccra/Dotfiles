-- Hyprland Lua config (converted from hyprland.conf)
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


--------------------
------ MONITORS ----
--------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- What the Displays panel of the bar saves comes on top of these (displays.lua).
require("displays").setup({
    main = "HDMI-A-2",   -- the external monitor has workspace 1
    {
        output = "",
        mode = "preferred",
        position = "auto",
        scale = "auto",
    },
    -- The LG 27GL850 has a 2560x1440 panel and also accepts 4K, which it shrinks to fit,
    -- blurring text. 60 Hz is the fastest native mode this HDMI link carries.
    {
        output = "desc:LG Electronics 27GL850",
        mode = "2560x1440@59.95",
        position = "auto",
        scale = 1,
    },
})

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})

hl.env("GDK_SCALE", "0.5")


-----------------------
------ MY PROGRAMS ----
-----------------------

-- Set programs that you use
local terminal = "kitty"            -- its own process: float and size rules follow the spawned process
local sharedTerminal = "kitty -1"   -- a window in the background kitty started below, which opens at once
-- A program in one of these terminals. Its class, such as kitty-lf, gives it an icon of its own on the bar.
local function inTerminal(kitty, program)
    return kitty .. " --app-id kitty-" .. program .. " -e " .. program
end
local fileManager = inTerminal(sharedTerminal, "lf")
local menu = 'qs ipc call panels toggle launcher || fuzzel'   -- fuzzel if Quickshell is not running
local browser = "zen-browser"
local claude = "claude-desktop --password-store=gnome-libsecret"


---------------------
------ AUTOSTART ----
---------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("hypridle")         -- turns the screens off after a while (hypridle.conf)
    hl.exec_cmd("shellbar start")   -- the bar, its panels and notifications (~/.local/bin/shellbar)
    hl.exec_cmd("hyprpm reload")    -- loads the plugins (Glass and Solid text in docs/look.md); this file is then read again
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd(sharedTerminal .. " --start-as=hidden")   -- holds kitty ready with no window of its own
    -- hl.exec_cmd("kitten panel --edge=background --config .config/kitty/kitty_transparent.conf cava")
    hl.exec_cmd("xrdb /home/gus/.config/x11/xresources")
    -- The rule is for the first window of each. Later ones open where you are.
    hl.exec_cmd(browser, { workspace = "1 silent" })
    hl.exec_cmd(claude, { workspace = "2 silent" })
    -- put cursor on workspace 1
    hl.dispatch(hl.dsp.focus({ workspace = 1 }))
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-- A monitor comes on with the last wallpaper it had, which can be of the other theme.
hl.on("monitor.added", function()
    hl.timer(function() hl.exec_cmd("setbg") end, { timeout = 1500, type = "oneshot" })
end)


---------------------------------
------ ENVIRONMENT VARIABLES ----
---------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "16")
hl.env("HYPRCURSOR_SIZE", "16")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")


-----------------------
------ PERMISSIONS ----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not
-- applied on-the-fly for security reasons

-- hl.config({
--     ecosystem = {
--         enforce_permissions = true,
--     },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


---------------------------
------ LOOK AND FEEL ------
---------------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/

local function read_theme()   -- written by ~/.local/bin/theme from ~/.config/theme/palette.sh
  local ok, written = pcall(dofile, os.getenv("HOME") .. "/.local/state/theme/hyprland.lua")
  local theme = {
    name = "dark",
    active_border = "rgba(ccba9aff)", inactive_border = "rgba(484848ff)",
  }
  for key, value in pairs(ok and written or {}) do theme[key] = value end
  return theme
end
local theme = read_theme()

-- What is changed in the UI tweaks panel of the bar comes on top of these (tweaks.lua).
require("tweaks").setup({
  gaps_in          = 2,
  gaps_out         = 3,
  border_size      = 2,
  rounding         = 8,
  shadow           = false, -- a drop shadow under windows and panels
  shadow_size      = 30,   -- how far it reaches, in pixels
  shadow_strength  = 0.35, -- how dark it is at the edge, up to 1
  shadow_drop      = 8,    -- how much lower than the window it lies, in pixels
  active_opacity   = 0.93, -- the focused window
  inactive_opacity = 0.8,  -- the others
  panel_opacity    = 0.9,
  bar_opacity      = 0.7,  -- the chips on the bar
  light_match      = 1.6,  -- the power that opacities get in light, to look like those in dark
  solid_text       = true, -- only backgrounds are see-through, if its plugin is installed: see docs/look.md
  text_contrast    = 3,    -- what the glass keeps text at, whatever is behind. 0 is off
  blur             = true,
  blur_size        = 8,
  blur_passes      = 2,
  glass            = true,   -- if its plugin is installed: see docs/look.md
  lens_bend        = 4,    -- how much its edges bend: above 1, they mirror what is behind
  lens_reach       = 20,   -- how far in they do, in % of the way to the middle of a window
  lens_rainbow     = 0,    -- how far apart the colours go there, up to 1
  shine_top        = 0,    -- light on the edges from above, up to 1
  shine_glow       = 0,    -- a glow all along them, up to 1
  shine_rim        = 0,    -- a bright line round them, up to 1
  animations       = true,
  animation_speed  = 1,    -- 2 is twice as fast
}, theme)

-- `theme` calls the first of these when it switches between light and dark, and the second once
-- it has told every open program.
function theme_changed()
  theme = read_theme()
  hl.config({ general = { col = { active_border = theme.active_border, inactive_border = theme.inactive_border } } })
  tweaks.use_theme(theme)
end
function theme_settled() tweaks.theme_settled() end

hl.config({
    general = {
        -- Between workspaces, seen only as they slide past. The gaps key and the panel leave it alone.
        gaps_workspaces = 50,

        col = {
            active_border = theme.active_border,
            inactive_border = theme.inactive_border,
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "scrolling",

        snap = {
            enabled = true,
            respect_gaps = true,
        },
    },

    decoration = {
        rounding_power = 2,

        -- What the UI tweaks panel sets for these is in tweaks.lua. They are always on, as the glass
        -- plugin cannot do without, and have no colour while the panel has them off.
        shadow = {
            enabled = true,
            render_power = 2,   -- how they fade out, as in Shadow.qml of Quickshell
        },

        blur = {
            vibrancy = 0.1696,
            popups = true,
        },
    },

    -- The windows of a workspace lie in a strip that runs on past the screen. Which way it runs
    -- goes by the bar: see bar_changed.
    -- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
    scrolling = {
        column_width = 1,                  -- a new window fills the screen, up to 1
        explicit_column_widths = "0.5, 1", -- what Super + Z goes through
        wrap_focus = false,
        wrap_swapcol = false,
    },

    -- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
    -- (the two `master { }` blocks in the old config are merged here)
    master = {
        new_on_top = true,
        mfact = 0.5,
        orientation = "center",
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0, -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background. :(
        enable_swallow = true,
        swallow_regex = "kitty.*",   -- the whole class: also kitty-lf and the like
        mouse_move_enables_dpms = true, -- wake the display when the mouse/touchpad moves
        key_press_enables_dpms = true, -- optional: wake it on any key press too
    },
})

-- Default curves, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

-- Windows and workspaces move as they do in macOS: off quickly, then a long, soft landing
-- without a bounce. A spring also keeps its speed when something else is asked of it on the
-- way, where a curve starts again from a standstill.
tweaks.spring("settle", 20, 1)
-- Going to another workspace always starts afresh, so it gets a curve. This one sets off at
-- about the speed of the fingers, where a spring would hesitate as they lift.
hl.curve("glide", { type = "bezier", points = { { 0.32, 0.72 }, { 0, 1 } } })

tweaks.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
tweaks.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
tweaks.animation({ leaf = "windows", enabled = true, speed = 5, spring = "settle" })     -- a spring goes by its own speed, not this one
tweaks.animation({ leaf = "windowsIn", enabled = true, speed = 5, spring = "settle", style = "popin 90%" })
tweaks.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "glide", style = "popin 92%" })
tweaks.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
tweaks.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
tweaks.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
tweaks.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
tweaks.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
tweaks.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
tweaks.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
tweaks.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
-- The scratchpad drops in from above, and goes back up: "bottom" is where it leaves from.
tweaks.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 5, spring = "settle", style = "slidevert top" })
tweaks.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 5, spring = "settle", style = "slidevert bottom" })
tweaks.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding = 0,
-- })
-- hl.window_rule({
--     name = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding = 0,
-- })


-----------------
------ INPUT ----
-----------------

-- A held key repeats after `delay` ms, `rate` times a second: what is typed, and the binds made
-- with repeats.bind.
local REPEAT = { delay = 300, rate = 50 }
require("repeats").setup(REPEAT)

hl.config({
    input = {
        kb_layout = "gb",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        repeat_delay = REPEAT.delay,
        repeat_rate = REPEAT.rate,

        follow_mouse = 1,

        sensitivity = 0.1, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
    },

    cursor = {
        inactive_timeout = 4,
    },
})

-- Per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name = "mosart-semi.-2.4g-input-device-mouse",
    -- was -5 in the old config; valid range is -1.0 to 1.0, so hyprlang clamped
    -- it to -1 anyway. Stated explicitly here to avoid a runtime type error.
    sensitivity = -1.0,
})


-----------------------
------ KEYBINDINGS ----
-----------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- See https://wiki.hypr.land/Configuring/Basics/Binds/ for more
-- Super alone opens something, goes to it, or does an everyday action.
-- With Shift, a place takes the window there, and an app's letter opens its small panel.
-- With Alt, it changes a setting of the desktop, such as its theme or do not disturb.
--
-- Holding Super shows what the keys do with it, and Super + F1 has all of them, to search. Both
-- show every bind that has a description, written "Group: what it does". Binds with the same
-- modifiers and description share a line, keys in this order.
require("hints").setup({ after = 500 })   -- ms

-- ── System ──
local screenshot = "~/.config/quickshell/scripts/screenshot.sh"
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("qs ipc call panels toggle keys"), { description = "System: Search all keys" })
hl.bind(mainMod .. " + BackSpace", hl.dsp.exec_cmd("qs ipc call panels toggle power"), { description = "System: Power menu" })
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd(screenshot), { description = "System: Screenshot of a region" })
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.exec_cmd(screenshot .. " full"), { description = "System: Screenshot of the screen" })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("qs ipc call panels toggle calendar"), { description = "System: Calendar" })
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("qs ipc call panels toggle tasks"), { description = "System: Tasks" })
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("qs ipc call panels toggle media"), { description = "System: Media" })
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("qs ipc call panels toggle notifications"), { description = "System: Notifications" })
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("qs ipc call panels toggle displays"), { description = "System: Displays" })
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"), { description = "System: Reload Hyprland" })
hl.bind("XF86Display", function()
    hl.timer(function()
        hl.dispatch(hl.dsp.dpms({ action = "disable" }))
    end, { timeout = 500, type = "oneshot" })
end, { description = "System: Turn the screens off" })

-- ── Desktop ──
local GAP_STEP = 2
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("shellbar toggle"), { description = "Desktop: Show or hide the bar" })
hl.bind(mainMod .. " + ALT + B", hl.dsp.exec_cmd("shellbar flip"), { description = "Desktop: Bar on top or left" })
hl.bind(mainMod .. " + ALT + A", hl.dsp.exec_cmd("qs ipc call panels toggle tweaks"), { description = "Desktop: UI tweaks" })
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("theme toggle"), { description = "Desktop: Light or dark" })
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("qs ipc call toggles flip nightlight || ~/.config/quickshell/scripts/toggle.sh nightlight toggle"), { description = "Desktop: Night light" })
hl.bind(mainMod .. " + ALT + Z", hl.dsp.exec_cmd("qs ipc call toggles flip dnd"), { description = "Desktop: Do not disturb" })
hl.bind(mainMod .. " + ALT + W", hl.dsp.exec_cmd("qs ipc call panels toggle wallpapers"), { description = "Desktop: Wallpapers" })
hl.bind(mainMod .. " + ALT + G", function() tweaks.toggle("gaps") end, { description = "Desktop: Gaps on or off" })
hl.bind(mainMod .. " + ALT + C", function() tweaks.toggle("corners") end, { description = "Desktop: Round corners on or off" })
hl.bind(mainMod .. " + ALT + E", function() tweaks.toggle("borders") end, { description = "Desktop: Borders on or off" })
hl.bind(mainMod .. " + ALT + O", function() tweaks.toggle("opacity") end, { description = "Desktop: Transparency on or off" })
repeats.bind(mainMod .. " + ALT + minus", function() tweaks.step("gaps_in", -GAP_STEP) end, { description = "Desktop: Inner gaps narrower / wider" })
repeats.bind(mainMod .. " + ALT + equal", function() tweaks.step("gaps_in",  GAP_STEP) end, { description = "Desktop: Inner gaps narrower / wider" })
repeats.bind(mainMod .. " + ALT + SHIFT + minus", function() tweaks.step("gaps_out", -GAP_STEP) end, { description = "Desktop: Outer gaps narrower / wider" })
repeats.bind(mainMod .. " + ALT + SHIFT + equal", function() tweaks.step("gaps_out",  GAP_STEP) end, { description = "Desktop: Outer gaps narrower / wider" })

-- ── Apps ──
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(sharedTerminal), { description = "Apps: Terminal" })
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu), { description = "Apps: Launcher" })
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser), { description = "Apps: Browser" })
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd(fileManager), { description = "Apps: Files" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunderbird"), { description = "Apps: Email" })
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("thunderbird-window calendar"), { description = "Apps: Calendar" })
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("tasks app"), { description = "Apps: Tasks" })
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("logseq"), { description = "Apps: Logseq" })
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("spotify"), { description = "Apps: Spotify" })
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(claude), { description = "Apps: Claude" })
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd(browser .. " --new-window https://lichess.org"), { description = "Apps: Lichess" })
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(inTerminal(terminal, "impala"), { float = true, size = "400 500" }), { description = "Apps: Wi-Fi" })
hl.bind(mainMod .. " + F4", hl.dsp.exec_cmd(inTerminal(terminal, "wiremix"), { float = true, size = "600 400" }), { description = "Apps: Audio mixer" })
hl.bind(
    mainMod .. " + F11",
    hl.dsp.exec_cmd(
        "mpv --untimed --no-cache --no-osc --no-input-default-bindings --profile=low-latency "
            .. "--input-conf=/dev/null --title=webcam $(ls /dev/video[0,2,4,6,8] | tail -n 1)"
    ),
    { description = "Apps: Webcam" }
)

-- ── Windows ──
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Windows: Close" })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(), { description = "Windows: Fullscreen" })
hl.bind(mainMod .. " + Z", function() toggle_half() end, { description = "Windows: Half the screen or all of it" })
hl.bind(mainMod .. " + V", function() toggle_shared() end, { description = "Windows: Share a place with the one before, or not" })
-- The size a tiled window takes when it is set floating. A `size` window rule applies only
-- as a window opens. kitty.conf has the same size, for a terminal that opens floating.
local FLOAT_SIZE = { x = 700, y = 500 }
function toggle_float()
    local window = hl.get_active_window()
    if not window then return end
    local tiled = not window.floating
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    if tiled then hl.dispatch(hl.dsp.window.resize(FLOAT_SIZE)) end
end
hl.bind(mainMod .. " + SHIFT + Space", function() toggle_float() end, { description = "Windows: Float or tile" })
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pin(), { description = "Windows: Pin a floating window" })
for _, to in ipairs({ { "H", "left" }, { "J", "down" }, { "K", "up" }, { "L", "right" } }) do
    local key, direction = to[1], to[2]
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = direction }), { description = "Windows: Focus left, down, up, right" })
    hl.bind(mainMod .. " + SHIFT + " .. key, function() move_window(direction) end, { description = "Windows: Move left, down, up, right" })
end

-- ── Workspaces ──
-- The numbers are further down, after swipe_to.
hl.bind(mainMod .. " + Tab", function() previous_workspace() end, { description = "Workspaces: Previous" })
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"), { description = "Workspaces: Show scratchpad" })
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }), { description = "Workspaces: Move window to scratchpad" })

-- ── Media ──
-- A key for the volume or the brightness, with what level-key.sh is asked for.
local function level_key(keys, what, options)
    repeats.bind(keys, function(held)
        hl.exec_cmd("~/.config/hypr/level-key.sh " .. what .. (held and " held" or ""))
    end, options)
end
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("playerctl play-pause"), { description = "Media: Play or pause" })
hl.bind(mainMod .. " + Comma", hl.dsp.exec_cmd("playerctl previous"), { description = "Media: Previous / next track" })
hl.bind(mainMod .. " + Period", hl.dsp.exec_cmd("playerctl next"), { description = "Media: Previous / next track" })
level_key(mainMod .. " + Minus", "volume - 2", { description = "Media: Volume down / up" })
level_key(mainMod .. " + Equal", "volume + 2", { description = "Media: Volume down / up" })
hl.bind(mainMod .. " + SHIFT + Minus", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { description = "Media: Mute" })

-- ── Workspaces and the strip of windows in each ──
-- swipe_to(n) goes to workspace n by way of the ones between it and the one on
-- show: those that are open on the same monitor. Each passes at an even speed, and
-- the last one eases in. Quickshell's bar calls it too.
local SWIPE_STEP, SWIPE_MOST = 120, 400   -- ms for one workspace, and for all that are passed
local SWIPE_LAST = 500                    -- ms for the one it ends on
local swipe = {}                          -- workspaces still to come
local here, before                        -- for Super + Tab, which skips those only passed

-- Workspaces lie along the bar, and the strip of windows in each runs across it. With the bar
-- down the left, workspaces are one above the other and windows side by side. With it across
-- the top, workspaces are side by side and windows one above the other.
local lie                                 -- of the workspaces: "horizontal" or "vertical"
local function slide(ms, curve)
  local style = lie == "vertical" and "slidevert" or "slide"
  tweaks.animation({ leaf = "workspaces", enabled = true, speed = ms / 100, bezier = curve, style = style })
end

-- Three fingers swipe to another workspace one way, and along the windows the other way.
-- See https://wiki.hypr.land/Configuring/Basics/Gestures/
local WINDOW_PACE = 3                     -- how far windows go for what the fingers do
local function swipes(windows, workspaces)
  hl.gesture({ fingers = 3, direction = windows, action = "scroll_move", scale = WINDOW_PACE })
  hl.gesture({ fingers = 3, direction = workspaces, action = "workspace" })
end
local function no_swipes(windows, workspaces)
  hl.gesture({ fingers = 3, direction = windows, action = "unset", scale = WINDOW_PACE })
  hl.gesture({ fingers = 3, direction = workspaces, action = "unset" })
end

-- `shellbar` calls this after moving the bar.
function bar_changed()
  local file = io.open((os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state") .. "/shellbar")
  local bar = file and file:read("l")
  if file then file:close() end
  local now = bar == "left" and "vertical" or "horizontal"
  if now == lie then return end
  local across = now == "vertical" and "horizontal" or "vertical"
  if lie then no_swipes(now, lie) end     -- the windows went the way that the workspaces go now
  lie = now
  swipes(across, now)
  hl.config({ scrolling = { direction = across == "horizontal" and "right" or "down" } })
  slide(SWIPE_LAST, "glide")
end
bar_changed()

hl.config({
  gestures = {
    workspace_swipe_min_speed_to_force = 15,  -- a short flick is enough
    workspace_swipe_direction_lock = false,   -- the fingers can turn back, and go past where they began
  },
})

-- A place in the strip holds one window, or several that share it. This is the place of a
-- window, or nothing for one that floats.
local function place_of(window)
  return window and window.layout and window.layout.column
end
-- Whether there is another place `step` further along the strip.
local function has_place(window, step)
  local index = place_of(window).index + step
  for _, other in ipairs(hl.get_windows({ workspace = window.workspace, floating = false })) do
    local place = place_of(other)
    if place and place.index == index then return true end
  end
  return false
end
-- The bar shows the windows in this order: services/Strip.qml of Quickshell.
local function strip_changed() hl.dispatch(hl.dsp.event("strip")) end

-- Brings the window in use whole into sight again, after the room for windows has changed. The bar
-- calls it when it comes, goes or moves. For other workspaces Hyprland does it on the way there.
function fit_strip()
  if place_of(hl.get_active_window()) then hl.dispatch(hl.dsp.layout("colresize +0")) end
end
hl.on("config.props_refreshed", fit_strip)   -- such as for wider gaps

-- Takes the window past the next one along the strip, with those that share its place. Across
-- it, the window changes places with one of those. At the end of the strip it goes to the next
-- monitor, if there is one that way.
function move_window(direction)
  local window = hl.get_active_window()
  if not window then return end
  local step = (direction == "left" or direction == "up") and -1 or 1
  local along = (direction == "left" or direction == "right") == (lie == "vertical")
  if along and place_of(window) and has_place(window, step) then
    hl.dispatch(hl.dsp.layout("swapcol " .. (step < 0 and "l" or "r")))
  else
    hl.dispatch(hl.dsp.window.move({ direction = direction }))
  end
  strip_changed()
end

-- Puts the window in the place of the one before it, or takes it out to a place of its own.
function toggle_shared()
  local window = hl.get_active_window()
  local place = place_of(window)
  if not place then return end
  local to = #place.windows == 1 and has_place(window, -1) and "prev" or "next"
  if #place.windows == 1 and to == "next" and not has_place(window, 1) then return end
  hl.dispatch(hl.dsp.layout("consume_or_expel " .. to))
  strip_changed()
end

-- Makes the window half as long as the screen, or as long again. Halves lie side by side.
function toggle_half()
  local window = hl.get_active_window()
  if not place_of(window) then return end
  hl.dispatch(hl.dsp.layout("colresize +conf"))
  -- The last of the strip would have nothing beside it. Going by the one before brings both in sight.
  if place_of(window).width < 1 and has_place(window, -1) and not has_place(window, 1) then
    hl.dispatch(hl.dsp.layout("focus " .. (lie == "vertical" and "l" or "u")))
    hl.dispatch(hl.dsp.layout("focus " .. (lie == "vertical" and "r" or "d")))
  end
end

-- Makes the window larger or smaller, by pixels. Along the strip the layout has to do it: it
-- keeps the window in sight, where a plain resize stops at the edge of the screen.
function resize_window(x, y)
  local window = hl.get_active_window()
  if not window then return end
  local by = lie == "vertical" and x or y
  if by ~= 0 and place_of(window) then
    local size = lie == "vertical" and window.monitor.width or window.monitor.height
    hl.dispatch(hl.dsp.layout(("colresize %+.3f"):format(by * window.monitor.scale / size)))
  else
    hl.dispatch(hl.dsp.window.resize({ x = x, y = y, relative = true }))
  end
end

local function note_workspace()
  local ws = hl.get_active_workspace()
  if #swipe > 0 or not ws or (ws.id or 0) < 1 or ws.id == here then return end
  here, before = ws.id, here
end
hl.on("workspace.active", note_workspace)
hl.on("monitor.focused", note_workspace)

note_workspace()

local swipe_run = 0
local function swipe_step(run, ms, passing)
  if run ~= swipe_run then return end     -- another swipe has started since
  local id = table.remove(swipe, 1)
  if #swipe == 0 then
    -- After passing others it is already fast, and goes on at that speed.
    slide(SWIPE_LAST, passing and "easeOutQuint" or "glide")
    hl.dispatch(hl.dsp.focus({ workspace = id }))
    note_workspace()
    if not passing then return end
    -- For the next switch, once this one is over: a change would show in it.
    hl.timer(function()
      if run == swipe_run then slide(SWIPE_LAST, "glide") end
    end, { timeout = tweaks.time(SWIPE_LAST) + 50, type = "oneshot" })
  else
    slide(ms, "linear")
    hl.dispatch(hl.dsp.focus({ workspace = id }))
    hl.timer(function() swipe_step(run, ms, true) end, { timeout = tweaks.time(ms), type = "oneshot" })
  end
end

function previous_workspace()
  local last = hl.get_last_workspace()   -- until a switch has been noted since the config loaded
  local id = before or last and last.id
  if id and id > 0 then swipe_to(id) end
end

function swipe_to(id)
  local target = hl.get_workspace(id)
  local monitor = target and target.monitor or hl.get_active_monitor()
  local from = monitor.active_workspace and monitor.active_workspace.id or id
  local passed = {}
  for _, ws in ipairs(hl.get_workspaces()) do
    local on_way = ws.id or 0   -- the scratchpad has no number
    if on_way > 0 and ws.monitor and ws.monitor.name == monitor.name
      and on_way > math.min(from, id) and on_way < math.max(from, id) then
      table.insert(passed, on_way)
    end
  end
  table.sort(passed, function(a, b) if from < id then return a < b else return a > b end end)
  table.insert(passed, id)
  if not tweaks.used("animations") then passed = { id } end   -- nothing would be seen sliding past
  swipe, swipe_run = passed, swipe_run + 1
  swipe_step(swipe_run, math.floor(math.min(SWIPE_STEP, SWIPE_MOST / #passed)))
end

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, function() swipe_to(i) end, { description = "Workspaces: Go to workspace" })
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), { description = "Workspaces: Move window to workspace" })
end

-- Step through open workspaces with mainMod + [ and ]
hl.bind(mainMod .. " + bracketleft", hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces: Previous / next open" })
hl.bind(mainMod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces: Previous / next open" })

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces: Next / previous" })
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces: Next / previous" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Windows: Move" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows: Resize" })

-- Laptop multimedia keys for volume and LCD brightness
level_key("XF86AudioRaiseVolume", "volume + 5", { locked = true })
level_key("XF86AudioLowerVolume", "volume - 5", { locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
level_key("XF86MonBrightnessUp", "brightness + 5", { locked = true })
level_key("XF86MonBrightnessDown", "brightness - 5", { locked = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Switch to a submap called `resize`.
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"), { description = "Windows: Resize mode" })

-- Binds inside the callback are scoped to the submap; no reset keyword needed.
hl.define_submap("resize", function()
    for _, by in ipairs({ { "H", -30, 0 }, { "J", 0, 30 }, { "K", 0, -30 }, { "L", 30, 0 } }) do
        local key, x, y = by[1], by[2], by[3]
        repeats.bind(key, function()
            resize_window(x, y)
        end, { description = "Resize mode: Narrower, taller, shorter, wider" })
    end

    -- Use `reset` to go back to the global submap
    hl.bind("escape", hl.dsp.submap("reset"), { description = "Resize mode: Leave" })
end)


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

hl.window_rule({ name = "tile-nsxiv", match = { class = "Nsxiv" }, tile = true })
hl.window_rule({ name = "center-all", match = { class = ".*" }, center = true })
hl.window_rule({ name = "opaque-media", match = { class = "mpv|Nsxiv" }, opaque = true })
hl.window_rule({ name = "opaque-pip", match = { title = "Picture-in-Picture|Fladder" }, opaque = true })
hl.window_rule({ name = "float-size", match = { float = true }, size = FLOAT_SIZE.x .. " " .. FLOAT_SIZE.y })
hl.window_rule({ name = "float-save-dialog", match = { title = "^Save Image.*" }, float = true })

hl.layer_rule({ name = "no-anim-bar", match = { namespace = "^(quickshell-fade|quickshell-bar|quickshell-small)$" }, no_anim = true })   -- what is on them moves by itself
hl.layer_rule({ name = "blur-shell", match = { namespace = "^(launcher|quickshell|quickshell-bar)$" }, blur = true })
hl.layer_rule({ name = "ignore-alpha-shell", match = { namespace = "^(launcher|quickshell|quickshell-bar|quickshell-stage|quickshell-small)$" }, ignore_alpha = 0 })

-- Glass for windows, the bar and its panels. It is a lens at the edges. What the UI
-- tweaks panel sets for it is in tweaks.lua, such as the bending and the light on the edges.
if hl.plugin.hyprglass then
    local glass = hl.plugin.hyprglass
    glass.config({
        refraction_flow   = 1,   -- straight in from each edge, and not towards the middle
        refraction_spread = 0,   -- it ends, instead of fading out across the whole window
        lens_distortion   = 0,
        bevel_size        = 4,   -- the width of the bright line round the edge, in pixels
        saturation        = 1,
        vibrancy          = 0,
        adaptive_dim      = 0,
        adaptive_boost    = 0,
    })
    -- "contour" follows what is drawn: the panels are on a window that covers the whole screen.
    -- How solid that has to be is in tweaks.lua, as it goes by the opacities.
    -- "light" has the values of the bar, which tooltips and the volume readout share: see tweaks.lua.
    glass.layer("quickshell-bar",   { mask_mode = "contour", theme = "light" })
    glass.layer("quickshell-small", { mask_mode = "contour", theme = "light" })
    glass.layer("quickshell-stage")   -- "contour" too, while there is a panel on it: see tweaks.lua
    -- The wallpaper that windows fade towards under the bar. It is no lens, and only blurs the
    -- windows below: in full from where the wallpaper is this solid, and less as that lets go.
    glass.preset("soft", {
        refraction_strength  = 0,
        chromatic_aberration = 0,
        specular_strength    = 0,
        fresnel_strength     = 0,
        bevel_strength       = 0,
        adaptive_contrast    = 0,
        brightness           = 1,
        edge_thickness_px    = 1,
    })
    glass.layer("quickshell-fade", { preset = "soft", mask_mode = "alpha", mask_threshold = 0.001, mask_feather = 0.45 })
end

hl.window_rule({ name = "ws-logseq", match = { class = "Logseq" }, workspace = "6 silent" })
hl.window_rule({ name = "ws-thunderbird", match = { class = "org.mozilla.Thunderbird" }, workspace = "7 silent" })
hl.window_rule({ name = "ws-slack", match = { class = "Slack" }, workspace = "8 silent" })
hl.window_rule({ name = "ws-spotify", match = { class = "spotify" }, workspace = "9 silent" })

-- Ignore maximize requests from apps. You'll probably like this.
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = true,
    },
    no_focus = true,
})

-- The scratchpad floats over the workspace below, which shows all round it.
hl.workspace_rule({ workspace = "special:magic", gaps_out = 60 })
