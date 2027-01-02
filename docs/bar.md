# The bar and its panels

[← README](../README.md)

![Quick settings](images/quick-settings.jpg)

Quickshell draws the bar (`.config/quickshell/`) along the top or the left edge:
`shellbar top` or `shellbar left`, or Super + Alt + B to switch. The choice is kept in
`~/.local/state/shellbar`, and is top until one is made.

Panels and notifications grow out of the bar's chips. A panel closes when the pointer
leaves it and the bar, on <kbd>Esc</kbd> or on a click outside it; `qs ipc call panels toggle <name>`
opens one from a script. Resting on volume or brightness slides out a slider to drag.
While the bar is hidden (Super + B), resting the pointer on the top or left edge of
the screen brings it out there, over the windows, until the pointer leaves, also while the launcher is open. The edge
is as deep as the gap and border beside the windows, and never less than 2 pixels. Over windows
it is lit in full, and they blur and fade into the wallpaper under it (`windows/BarFade.qml`). A bar that is
always there has room of its own, and dims what is not in use. Windows further along the strip slide
out of sight at its edge.

New notifications show at the bell for as long as their program asks, or else 10 seconds (5 for minor ones); urgent
ones stay until they are closed. One stays longer under the pointer, and goes soon after it leaves.
Its cross or a right click closes it, and with several there, "Dismiss all" closes all of them.
They stay in the history.

The bell opens the notification history, which lasts until logout: click an entry to
open it, or its cross to remove it. That brings the program's window forward, on whichever
workspace it is (`services/Attention.qml`). Changing the volume or brightness shows the new
level briefly on the focused monitor (`windows/OsdCard.qml`). At the end of the range it shows
too, and the slider stretches against the end and springs back, once for each press, however
long the key is held. The keys go through `.config/hypr/level-key.sh`.

Do not disturb (Super + Alt + Z, or a right click on the bell) keeps new notifications off the
screen. They wait in the history. The key says in the same place whether it is now on or off,
so it can be used while the bar is hidden or a window is fullscreen.

| Bar module          | Left click            | Other                                   |
| ------------------- | --------------------- | --------------------------------------- |
| Clock               | Calendar panel        |                                         |
| Next event          | Its details           | Right click: sync calendars now         |
| Media               | Media panel           | Right click: play/pause · scroll: skip  |
| Workspaces          | Switch workspace      | Scroll: next/previous occupied          |
| Stats (hover)       | System panel          | CPU, RAM, temperature, fan, disk        |
| Toggles (hover)     | Toggle setting        | Night light, Bluetooth, light or dark, screenshot |
| Network             | Quick settings        | Right click: impala                     |
| Brightness          | Quick settings        | Scroll: adjust                          |
| Volume              | Quick settings        | Middle: mute · right: wiremix · scroll  |
| Battery             | Quick settings        |                                         |
| Bell                | Notification history  | Right click: do not disturb             |
| ⏻                   | Power menu            |                                         |

| Left edge | System |
| --- | --- |
| ![The bar on the left, with quick settings](images/bar-left.jpg) | ![The system panel](images/system.jpg) |

| Notifications | Power menu |
| --- | --- |
| ![The notification history](images/notifications.jpg) | ![The power menu](images/power-menu.jpg) |

Each workspace has an icon per window, in the order of its strip (`services/Strip.qml`), and the one
in use stands out. They are Nerd Font glyphs chosen by window class in the `icons` list of
`.config/quickshell/bar/Workspaces.qml`; add a line there for a new app. A terminal program
opened by a key, the bar or the launcher has the class `kitty-<program>`, such as `kitty-lf`,
and shows the terminal icon unless it has a line. A key binding sets the class with
`inTerminal` in `.config/hypr/hyprland.lua`.

[`.config/quickshell/README.md`](../configs/.config/quickshell/README.md) is a guide to changing
any of this: what is where, how to read QML, and how to add a chip or a panel.

## Displays panel

![The displays panel](images/displays.jpg)

Super + Shift + D, or the Displays tile in quick settings, opens the displays panel
(`panels/DisplaysPanel.qml`). The arrow at its top goes to quick settings. In the panel:

- Extend, mirror, or use only the laptop's screen or only the external one.
- Drag a monitor in the map to where it stands. The outline shows where it will go.
- Choose the primary monitor, which has workspace 1.
- Pick a monitor, in the map or by its name, to turn it on or off and set its resolution,
  refresh rate, scale and rotation. The scale slider stops only at scales that fit the
  resolution, and the arrows turn the picture by a quarter.

**Apply** tries the changes for 15 seconds, and then they go back unless you choose **Keep**
(<kbd>Enter</kbd> does either). A layout is kept for each set of monitors that is connected
together, in `~/.local/state/displays.lua`, and used whenever exactly those are connected.
Other sets get the defaults at the top of `.config/hypr/hyprland.lua`; delete the file to
have those everywhere. `.config/hypr/displays.lua` applies and saves the layouts.

## UI tweaks panel

![The UI tweaks panel](images/ui-tweaks.jpg)

The UI tweaks tile in quick settings leads to the UI tweaks panel (`panels/TweaksPanel.qml`),
which sets for windows, the bar and its panels alike:

- **Windows**: the gaps between and around them, how round their corners are, and the width
  of their borders, in pixels.
- **Drop shadow**: on or off, how far it reaches, how dark it is, and how much lower than the
  window it lies. Panels, notifications and the readouts have [the same one](look.md#drop-shadow).
- **Transparency**: of the focused window, the others, the panels and the bar. Light and dark
  share these numbers and [look alike](look.md#transparency-in-light-and-dark): **Light boost** is how
  much further light goes for that. **Solid text** keeps text and pictures out of it, once
  [its plugin](look.md#solid-text) is installed. **Contrast** is what the glass keeps text at.
- **Blur**: on or off, and its size and passes. More passes cost more power.
- **Glass**: on or off, once [its plugin](look.md#glass) is installed. While it is on: how much its
  edges bend what is behind, how wide they are, how far apart the colours go there, and how
  much light falls on them. The blur settings count with and without it.
- **Animations**: on or off, and their speed. It counts for [everything that moves](look.md#motion).

Blur, glass and animations are off in [power saver mode](#power-mode), and come back after it
as they were.

Changes show at once, count for light and dark alike, and are kept in
`~/.local/state/tweaks.lua`. **Reset** goes back to the defaults, which are in
`.config/hypr/hyprland.lua`. `.config/hypr/tweaks.lua` applies and saves them.

These keys go with it. Gaps, corners and borders go on and off separately, for windows and
panels alike. What a key has turned off stays off, also after a restart, until the same key, a
change to it in the panel or **Reset** brings it back:

| Keys                        | Action                                     |
| --------------------------- | ------------------------------------------ |
| Super + Alt + A             | Open or close the panel                    |
| Super + Alt + G             | Gaps of windows on or off                  |
| Super + Alt + C             | Round corners on or off                    |
| Super + Alt + E             | Borders on or off                          |
| Super + Alt + O             | Transparency of windows on or off          |
| Super + Alt + − / =         | Inner gaps narrower / wider                |
| Super + Alt + Shift + − / = | Outer gaps narrower / wider                |

## Media panel

![The media panel](images/media.jpg)

Super + Shift + M, or a click on the media module, opens the media panel
(`panels/MediaPanel.qml`). While it is open:

| Key                                         | Action                       |
| ------------------------------------------- | ---------------------------- |
| <kbd>Space</kbd>                            | Play or pause                |
| <kbd>←</kbd> <kbd>→</kbd>                   | Seek 5 seconds               |
| <kbd>P</kbd> <kbd>N</kbd>                   | Previous or next track       |
| <kbd>↑</kbd> <kbd>↓</kbd>                   | Volume                       |
| <kbd>M</kbd>                                | Mute                         |

## Power mode

Saver, Balanced and Fast, by the battery in quick settings, set the `power-profiles-daemon`
profile, which is kept across restarts. The switch shows when the daemon is
running: `sudo systemctl enable --now power-profiles-daemon`.

The daemon starts at the end of the boot, and the bar waits for it, for up to 25 seconds. The
boot in turn waits for the network, by default until every interface is online, or for two
minutes when the ethernet port is empty. This lets it carry on with any one connection, or
after ten seconds without one:

```sh
sudo mkdir -p /etc/systemd/system/systemd-networkd-wait-online.service.d
printf '[Service]\nExecStart=\nExecStart=/usr/lib/systemd/systemd-networkd-wait-online --any --timeout=10\n' |
  sudo tee /etc/systemd/system/systemd-networkd-wait-online.service.d/any.conf
sudo systemctl daemon-reload
```

Fast comes on when mains power is connected, and the mode from before it comes back on
battery, each with a notification. A mode chosen in the meantime stays. What was last seen is
in `~/.local/state/mains-power.json`.

Saver also turns off blur, glass and animations, which cost the most of what is in the UI
tweaks panel.

In every mode the screens turn off after five minutes without the keyboard, mouse or touchpad,
but not while a video plays. Any of them turns them on again. The time is in
`.config/hypr/hypridle.conf`, and counts once hypridle is started again:
`pkill -x hypridle; hyprctl eval 'hl.exec_cmd("hypridle")'`.
