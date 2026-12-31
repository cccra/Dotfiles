# dotfiles

Hyprland, a bar with panels and a launcher in Quickshell, and everything themed from one palette.

https://github.com/user-attachments/assets/9d4a7126-c5df-4869-836c-c573f85cc1ea

| [![Glass](docs/images/glass.gif)](docs/look.md#glass) | [![Launcher](docs/images/launcher.gif)](docs/launcher.md) |
| --- | --- |
| [![Tasks](docs/images/tasks.jpg)](docs/calendar-and-tasks.md#tasks) | [![Wallpapers](docs/images/wallpapers.jpg)](docs/look.md#wallpapers) |

## Guides

- [Keys](docs/keys.md): or hold Super, or search them all with Super + F1
- [The bar and its panels](docs/bar.md): what each part does, monitors, UI tweaks, power modes, and when the screens turn off
- [How it looks](docs/look.md): light and dark in each program, wallpapers, solid text, glass
- [The launcher](docs/launcher.md): its tags, the specification, and which program opens a file
- [Calendar and tasks](docs/calendar-and-tasks.md): syncing with Nextcloud, and the tasks panel
- [Recording for LibriVox](docs/librivox.md): from the text to the MP3
- [Changing the bar](configs/.config/quickshell/README.md): where everything is, and recipes
- [A new computer](docs/setup.md): from the packages to each program's one-time settings

## Where to change things

`configs/` is linked into `~` and `scripts/` into `~/.local/bin`, so editing a file in either place
edits it here. In `configs/.config`:

| To change                                | Edit                                                        | Then                    |
| ---------------------------------------- | ----------------------------------------------------------- | ----------------------- |
| Colours                                  | `theme/palette.sh`                                          | `theme apply`           |
| Keys, startup programs, window rules     | `hypr/hyprland.lua`                                         | It reloads by itself    |
| When the screens turn off                | `hypr/hypridle.conf`                                        | [Start hypridle again](docs/bar.md#power-mode) |
| Gaps, blur, transparency, animations     | Super + Alt + A; the defaults are in `hypr/hyprland.lua`    |                         |
| The bar, panels and launcher             | `quickshell/`                                               | It reloads by itself    |
| Calendars and task lists                 | `vdirsyncer/config`, and `lists` in `quickshell/services/Tasks.qml` | `vdirsyncer discover` |
| The specification, links and folders     | `~/.config/specs/config.toml`, not in this repo             | Open the launcher       |
| What a file opens in                     | `xdg-mime default`; `scripts/.local/bin/openfile` for text  |                         |

After adding a file, link it with `stow -t ~ configs scripts`, from this folder.

## After an update

| Of             | Do                                                                              |
| -------------- | ------------------------------------------------------------------------------- |
| Hyprland       | `hyprpm update`, or there is no glass and no solid text                         |
| Spotify        | `spicetify backup apply`                                                        |
| The palette    | `theme apply` with LibreOffice closed, import `~/.local/state/theme/dark-reader.json` in Dark Reader, and restart Zen, Thunderbird, Logseq and Whatsie |

## When something is wrong

- **The bar**: `qs log` says why. To start it again: `pkill -x qs; sleep 1; shellbar start`.
- **Hyprland**: `hyprctl configerrors`.
- **Calendars or tasks don't sync**: `vdirsyncer sync` shows the error. After adding a list, run
  `vdirsyncer discover` first.
- **Passwords are asked for**: see [the keyring](docs/setup.md#keyring).
- **No battery, brightness or Wi-Fi on the bar**: the names of the hardware are different. See
  [a new computer](docs/setup.md#names-of-the-hardware).
