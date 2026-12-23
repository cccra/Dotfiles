# dotfiles

Configs and scripts for an Arch Linux desktop running **Hyprland**, with a
**Waybar** status bar and **Quickshell** popups. Deployed with GNU Stow.

## Layout

| Package    | Target           | Contents                                                        |
| ---------- | ---------------- | --------------------------------------------------------------- |
| `configs/` | `~`              | `~/.config/*` (Hyprland, Waybar, Quickshell, Neovim, shell, apps) and `~/.zprofile` |
| `scripts/` | `~/.local/bin`   | Helper scripts (dmenu helpers, `setbg`, `shellbar`, `theme`, …)  |

The Neovim config is built on NvChad. It installs its plugins the first time it
starts, at the versions in `lazy-lock.json`.

## Install

```sh
git clone https://gitlab.com/cccra/dotfiles ~/.local/src/dotfiles
cd ~/.local/src/dotfiles
stow -t ~ configs scripts
theme dark    # writes the colours that the configs include
```

Stow refuses to overwrite real files. If a target already exists, either move
it aside or run `stow --adopt -t ~ configs scripts` to pull your existing files
into the repo, then review them with `git diff`.

### Packages

Core: `hyprland hyprlock hyprsunset hyprpolkitagent waybar quickshell kitty
fuzzel dunst stow ttf-jetbrains-mono-nerd adw-gtk-theme`

Used by the bar and popups: `playerctl brightnessctl wireplumber wiremix
impala bluez-utils power-profiles-daemon grim slurp wl-clipboard jq htop
libsecret khal vdirsyncer python-icalendar`

Recommended: `noto-fonts-emoji` (emoji in calendar titles and notifications).

### Keyring

`gnome-keyring` stores the secrets used by `gh`, vdirsyncer, Slack and Chromium.
PAM unlocks it with the login password. The PAM files are in `/etc`, outside
stow, so edit them by hand on each machine.

1. Add the two `pam_gnome_keyring.so` lines to `/etc/pam.d/login`, in this order:

   ```
   auth       requisite    pam_nologin.so
   auth       include      system-local-login
   auth       optional     pam_gnome_keyring.so
   account    include      system-local-login
   session    include      system-local-login
   session    optional     pam_gnome_keyring.so auto_start
   password   include      system-local-login
   ```

2. Add this to the end of `/etc/pam.d/passwd`, so the keyring password follows
   the login password:

   ```
   password   optional     pam_gnome_keyring.so
   ```

3. Reboot and log in. PAM creates a keyring named `login` and unlocks it at each
   login.
4. If a prompt asks for the password of another keyring, such as `Default`, enter
   it and tick "Automatically unlock this keyring whenever I'm logged in". Its
   password is then kept in `login`.

If prompts continue, check that `~/.local/share/keyrings/login.keyring` exists
and run `journalctl -b | grep gkr-pam`.

## Status bar

`shellbar` picks the bar: `shellbar waybar`, `shellbar top` or `shellbar left`
(Super + Alt + B switches between top and left). The choice is kept in
`~/.local/state/shellbar` and starts at login.

- **waybar**: Waybar, with Quickshell popups and dunst for notifications.
- **top**, **left**: Quickshell's own bar along that edge. Panels and
  notifications grow out of its chips, and Quickshell receives the
  notifications itself. The bell opens the history, which lasts until logout;
  right click it for do not disturb. A panel closes when the pointer leaves it.
  Resting on volume or brightness slides out a slider to drag.
  While it is hidden (Super + B), resting the pointer on the top or left edge of
  the screen brings it out there, until the pointer leaves.

With Waybar, Waybar draws the bar (`.config/waybar/`). Clicking a module opens a Quickshell
popup (`.config/quickshell/`) through `qs ipc call panels toggle <name>`.
Popups close on <kbd>Esc</kbd> or a click outside them.

Changing the volume or brightness shows the new level briefly below the bar on
the focused monitor (`Osd.qml`). The notification panel lists dunst's history:
click an entry to show it again, or its cross to remove it.

| Bar module          | Left click            | Other                                   |
| ------------------- | --------------------- | --------------------------------------- |
| Clock               | Calendar popup        |                                         |
| Next event          | Calendar popup        | Right click: sync calendars now         |
| Media               | Media popup           | Right click: play/pause · scroll: skip  |
| Workspaces          | Switch workspace      | Scroll: next/previous occupied          |
| Stats (hover)       | System popup          | CPU, RAM, temperature, fan, disk        |
| Toggles (hover)     | Toggle setting        | Night light, do not disturb (right click: notification history), Bluetooth, light or dark, screenshot |
| Network             | Quick settings        | Right click: impala                     |
| Brightness          | Quick settings        | Scroll: adjust                          |
| Volume              | Quick settings        | Middle: mute · right: wiremix · scroll  |
| Battery             | Quick settings        |                                         |
| ⏻                   | Power menu            |                                         |

Workspace icons are Nerd Font glyphs chosen by window class in the
`window-rewrite` rules of `.config/waybar/config`; add a line there for a new
app.

### Media panel

Super + Shift + M, or a click on the media module, opens the media panel
(`MediaPanel.qml`). While it is open:

| Key                                         | Action                       |
| ------------------------------------------- | ---------------------------- |
| <kbd>Space</kbd>                            | Play or pause                |
| <kbd>←</kbd> <kbd>→</kbd>                   | Seek 5 seconds               |
| <kbd>P</kbd> <kbd>N</kbd>                   | Previous or next track       |
| <kbd>↑</kbd> <kbd>↓</kbd>                   | Volume                       |
| <kbd>M</kbd>                                | Mute                         |

### App launcher

Super + D opens the launcher (`LauncherPanel.qml`) at the bottom of the focused
monitor, as does resting the pointer on the middle of the screen's bottom edge, except over a
fullscreen window. Opened with the pointer, it closes when the pointer leaves it, unless
something has been typed. Type to search names and keywords; the apps
launched most come first, nearest the search field, counted in `~/.local/state/launcher.json`.
<kbd>↑</kbd> <kbd>↓</kbd>, <kbd>Tab</kbd> or Ctrl + J / K move the selection and
<kbd>Return</kbd> launches it. Any other Super key binding, or a change of workspace,
closes the launcher.

The eye on the selected app, or Ctrl + H, hides it. The eye in the search field, or
Ctrl + Shift + H, includes the hidden apps in the list, struck through, where the same
eye or key shows one again. Their
desktop entry ids are in `.config/quickshell/hidden-apps`, one per line.

fuzzel draws the menus of the scripts that use
`dmenu`, and is the launcher when Quickshell is not running.

### Power mode

Saver, Balanced and Fast, by the battery in quick settings, set the `power-profiles-daemon`
profile, which is kept across restarts. The switch shows when the daemon is
running: `sudo systemctl enable --now power-profiles-daemon`.

### Light and dark

`theme light`, `theme dark` or `theme toggle` switches the whole desktop, as does
Super + T and the switch in quick settings. Both sets of colours are in
`.config/theme/palette.sh`; run `theme apply` after editing it.

`theme` writes each app's colours to `~/.local/state/theme`, which the configs
include:

- **While running**: Quickshell, Hyprland, kitty, Waybar, Neovim, Spotify, GTK and
  Qt apps, Zen, Thunderbird, and any app or website that follows the desktop's colour scheme.
- **When next opened**: fuzzel and zathura.

GTK 3 apps take the colours through `adw-gtk-theme`. For Zen, `theme` writes
`userChrome.css`, `userContent.css` and `user.js` into the default profile, which
Zen reads when it starts. The lock screen is dark in both.

Thunderbird is themed the same way, in its own default profile: restart it after the
first `theme` and after editing the palette. It follows the desktop with its own
default theme. Select that once, in Add-ons and Themes → Themes → System theme — auto.
A message that sets its own colours keeps them in light; in dark, Thunderbird adapts
them, which the switch in the message header turns off. The colours of the window for
writing a message are not sent.

Claude Desktop is painted by a Claude Code mod, `.claude/skills/desktop-theme`, on its
Code pages. The app allows a mod's colours only there: Chat follows light and dark in the
app's own colours. A Code session on this computer reads both sets when it starts, and
the app keeps them. After editing the palette, start a new session. `make-colors.js` in
the mod is a copy from Claude Code's `plugin-authoring` skill: copy it again if an update
leaves some colours unpainted.

WhatsApp is themed in Whatsie, whose settings are not in this repo. Set them once: the
theme to follow the system, and the custom CSS file to `~/.local/state/theme/whatsie.css`.
It holds both sets, so the page switches with the desktop; restart Whatsie after editing
the palette. Whatsie's own dialogs and menus keep WhatsApp's colours.

Neovim's theme is `lua/themes/desktop.lua` in its config, which gives the palette's
colours their syntax roles.

Websites take the colours through the Dark Reader extension, which switches with
the desktop. Import `~/.local/state/theme/dark-reader.json` in its settings, under
Advanced → Import Settings, once and again after editing the palette. The import
keeps the site lists. Set sites that have their own dark theme, such as GitHub and
DuckDuckGo, to light in their settings: Dark Reader makes the dark version from the
light page. A site that follows the desktop by itself changes at the same moment as
Dark Reader, and keeps some of its dark colours until the page is reloaded.

Dark Reader's own On/Off switch, and its Alt+Shift+D shortcut, stop it following the
desktop. Tick Automation → Use system color scheme in its settings, or import the
file again. To turn it off for one site only, use the site switch beside it.

DuckDuckGo's links and switches take `web_link` from `userContent.css`, which `theme`
writes into Zen's profile. Zen reads it when it starts.

Spotify is themed with `spicetify`, by `.config/spicetify/Themes/palette`: the
look of spotify-tui, from the `text` theme of `spicetify-themes`. Select it once,
and run `spicetify backup apply` again after Spotify updates:

```sh
spicetify config current_theme palette color_scheme palette
spicetify backup apply
```

### Calendar

The calendar popup shows Nextcloud calendars. vdirsyncer syncs them to
`~/.local/share/calendars` every 15 minutes and khal reads them.

1. Create an app password in Nextcloud (Settings → Security → Devices & sessions).
2. Store it in the keyring:
   `secret-tool store --label="Nextcloud (vdirsyncer)" service vdirsyncer user gus`
3. First sync, then enable the timer:
   ```sh
   vdirsyncer discover && vdirsyncer metasync && vdirsyncer sync
   systemctl --user enable --now vdirsyncer.timer
   ```

The server address and username are in `.config/vdirsyncer/config`. Calendars
hidden from the eye button in the popup are listed in
`.config/khal/hidden-calendars`.

### Tasks

Super + Shift + T, or the tick on Quickshell's bar, opens the tasks panel
(`TasksPanel.qml`) with Nextcloud's Inbox, Next, Waiting, Scheduled and Someday lists.
The number on the bar counts the tasks due today or before.

- Type and press <kbd>Return</kbd> to add a task to the list shown. Words that start
  with @ become its tags, as do the tags the list is filtered by.
- <kbd>Tab</kbd> changes list. Click a tag to filter by it.
- Click a circle to complete a task, and again to undo that until the panel closes.
  A task that repeats has to be completed in Thunderbird or Nextcloud.

vdirsyncer keeps the lists in `~/.local/share/tasks`, with the same password and timer as
the calendars. The `tasks` script, which needs `python-icalendar`, reads and changes them:
`tasks` prints the open ones, and `tasks add inbox "Buy milk" @Out` adds one. To set
it up, after the calendars:

```sh
vdirsyncer discover nextcloud_tasks && tasks sync
```

To add a list, add it to `collections` in `.config/vdirsyncer/config` and to `lists` in
`Tasks.qml`, and run `discover` again. If a list is emptied on the server, vdirsyncer
refuses to empty it here: run `vdirsyncer sync --force-delete nextcloud_tasks/inbox`.

### Calendar and task windows

Super + Alt + C and Super + Alt + T open Thunderbird's calendar and tasks in windows of
their own, or go to them, as does the arrow at the top of either panel. Thunderbird
cannot do this itself, so it needs the small add-on in `.config/thunderbird-windows`:

1. Run `thunderbird-window pack ~/thunderbird-windows.xpi`.
2. In Thunderbird, open Add-ons and Themes, choose Install Add-on From File in the
   cogwheel menu, and pick that file.

Thunderbird syncs with Nextcloud by itself: add the calendars and task lists there with
New Calendar → On the Network. The windows have the classes `thunderbird-calendar` and
`thunderbird-tasks`.

## Key bindings

<kbd>Super</kbd> is the modifier. Full list in `.config/hypr/hyprland.lua`.

| Keys                         | Action                             |
| ---------------------------- | ---------------------------------- |
| Super + Return               | Terminal (kitty)                   |
| Super + D                    | App launcher                       |
| Super + W / E / M / N        | Browser / Thunderbird / Spotify / Logseq |
| Super + R                    | File manager (lf)                  |
| Super + Q                    | Close window                       |
| Super + F                    | Fullscreen                         |
| Super + Shift + Space        | Toggle floating                    |
| Super + H J K L              | Move focus                         |
| Super + Tab                  | Previous workspace                 |
| Super + Shift + Return       | Scratchpad workspace               |
| Super + B                    | Show/hide the bar                  |
| Super + Alt + B              | Switch between top and left bar    |
| Super + BackSpace            | Power menu                         |
| Super + Shift + C / T        | Calendar / tasks panel             |
| Super + Alt + C / T          | Calendar / tasks in Thunderbird    |
| Super + Shift + N            | Notification history               |
| Super + O                    | Night light                        |
| Super + T                    | Light or dark theme                |
| Super + P / , / .            | Play-pause / previous / next track |
| Super + − / =                | Volume down / up                   |
| Super + Alt + M              | Mute                               |
| Super + F4                   | Audio mixer (wiremix)              |
| Super + Shift + W            | Wi-Fi (impala)                     |
| Super + Shift + R            | Reload Hyprland                    |

Hyprland is configured in Lua, so `hyprctl dispatch` takes a Lua expression,
for example `hyprctl dispatch 'hl.dsp.focus({ workspace = 3 })'`.
`.config/waybar/scripts/float-term.sh` wraps this for opening a TUI in a
floating window.
