# Key bindings

[← README](../README.md)

![The hints while Super is held](images/key-hints.jpg)

<kbd>Super</kbd> is the modifier, and the keys follow a pattern:

- **Super** opens something, goes to it, or does an everyday action.
- **Super + Shift** takes the window to a place, or opens the small panel for an app's letter.
- **Super + Alt** changes a setting of the desktop, such as its theme or do not disturb.

**Hold Super** for half a second, and hints at the bottom of the screen show what each key does
with it. Hold Shift or Alt too, and they narrow to the keys that go with those. The next key does
what it says, and the hints go. They stay away while you use keys that you know, or the pointer.
In the resize mode they show its keys until you leave it.

Super + F1 has all of them. Type there to search what they do or their keys, such as `gaps` or
`shift x`: the matches stay lit and the rest fades.

They are set in `.config/hypr/hyprland.lua`, and a bind with a `description` shows in both. How
long to hold Super is `after` there, and `.config/hypr/hints.lua` follows the keys.

The keys for volume, brightness, gaps and resizing repeat while they are held, at the pace set by
`REPEAT` there. The newest key takes over, so you can go straight from one to its opposite.
`.config/hypr/repeats.lua` does the repeating.

| Keys                          | Action                                         |
| ----------------------------- | ---------------------------------------------- |
| Super + Return                | Terminal (kitty)                               |
| Super + D                     | Launcher                                       |
| Super + W / E / M / N         | Browser / Thunderbird / Spotify / Logseq       |
| Super + C / T                 | Calendar in Thunderbird / Planify              |
| Super + O                     | File manager (lf)                              |
| Super + A                     | Claude                                         |
| Super + G                     | Lichess                                        |
| Super + Shift + C / T / M / N | Calendar / tasks / media / notifications panel |
| Super + Shift + D             | Displays panel                                 |
| Super + Q                     | Close window                                   |
| Super + F                     | Fullscreen                                     |
| Super + V                     | Side by side or stacked                        |
| Super + Shift + Space         | Toggle floating                                |
| Super + Shift + P             | Pin a floating window                          |
| Super + H J K L               | Move focus                                     |
| Super + Shift + H J K L       | Move window                                    |
| Super + R                     | Resize with H J K L, until Esc                 |
| Super + 1 … 0                 | Go to workspace                                |
| Super + Shift + 1 … 0         | Move window to workspace                       |
| Super + [ / ]                 | Previous / next open workspace                 |
| Super + Tab                   | Last used workspace                            |
| Super + S                     | Scratchpad workspace                           |
| Super + Shift + S             | Move window to the scratchpad                  |
| Super + B                     | Show/hide the bar                              |
| Super + Alt + B               | Move the bar to the top or left                |
| Super + Alt + T               | Light or dark theme                            |
| Super + Alt + N               | Night light                                    |
| Super + Alt + Z               | Do not disturb                                 |
| Super + Alt + W               | Wallpapers                                     |
| Super + Alt + A               | UI tweaks                                      |
| Super + P / , / .             | Play-pause / previous / next track             |
| Super + − / =                 | Volume down / up                               |
| Super + Shift + −             | Mute                                           |
| Super + X / Shift + X         | Screenshot of a region / the screen            |
| Super + F4                    | Audio mixer (wiremix)                          |
| Super + Shift + W             | Wi-Fi (impala)                                 |
| Super + BackSpace             | Power menu                                     |
| Super + Shift + R             | Reload Hyprland                                |
| Super, held                   | Hints: what each key does with it              |
| Super + F1                    | All key bindings, to search                    |

Hyprland is configured in Lua, so `hyprctl dispatch` takes a Lua expression,
for example `hyprctl dispatch 'hl.dsp.focus({ workspace = 3 })'`.
`.config/quickshell/scripts/float-term.sh` wraps this for opening a TUI in a
floating window.
