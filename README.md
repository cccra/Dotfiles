# dotfiles

Configs and scripts for an Arch Linux desktop running **Hyprland**, with a
**Quickshell** status bar, panels and notifications. Deployed with GNU Stow.

## Layout

| Package    | Target           | Contents                                                        |
| ---------- | ---------------- | --------------------------------------------------------------- |
| `configs/` | `~`              | `~/.config/*` (Hyprland, Quickshell, Neovim, shell, apps) and `~/.zprofile` |
| `scripts/` | `~/.local/bin`   | Helper scripts (dmenu helpers, `setbg`, `shellbar`, `theme`, …)  |

The Neovim config is built on NvChad. It installs its plugins the first time it
starts, at the versions in `lazy-lock.json`.

## Install

```sh
git clone https://github.com/cccra/Dotfiles ~/.local/src/dotfiles
cd ~/.local/src/dotfiles
stow -t ~ configs scripts
theme dark    # writes the colours that the configs include
```

Stow refuses to overwrite real files. If a target already exists, either move
it aside or run `stow --adopt -t ~ configs scripts` to pull your existing files
into the repo, then review them with `git diff`.

### Packages

Core: `hyprland hyprlock hyprsunset hyprpolkitagent quickshell kitty
fuzzel stow ttf-jetbrains-mono-nerd adw-gtk-theme`

Used by the bar and its panels: `glib2 libnotify playerctl brightnessctl wireplumber wiremix
impala bluez-utils power-profiles-daemon grim slurp wl-clipboard jq htop fd file
libsecret khal vdirsyncer python-icalendar`

[Recording for LibriVox](#recording-for-librivox): `ffmpeg glib2 libpulse python-numpy`, and `tenacity`
to edit by hand

The [pages of a specification](#specification) in the launcher: `github-cli poppler zathura
zathura-pdf-poppler`

Wallpapers: `awww python-numpy python-pillow`, with `libjxl` for JPEG XL and `librsvg` for
SVG pictures

Recommended: `noto-fonts-emoji` (emoji in calendar titles and notifications).

Glass and solid text: `base-devel git cmake meson cpio`, to build [their](#glass)
[plugins](#solid-text)

Quickshell receives the notifications. Leave out other notification daemons, such as
`dunst`: D-Bus can start one before Quickshell, which then receives nothing.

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

Quickshell draws the bar (`.config/quickshell/`) along the top or the left edge:
`shellbar top` or `shellbar left`, or Super + Alt + B to switch. The choice is kept in
`~/.local/state/shellbar`, and is top until one is made.

Panels and notifications grow out of the bar's chips. A panel closes when the pointer
leaves it and the bar, on <kbd>Esc</kbd> or on a click outside it; `qs ipc call panels toggle <name>`
opens one from a script. Resting on volume or brightness slides out a slider to drag.
While the bar is hidden (Super + B), resting the pointer on the top or left edge of
the screen brings it out there, until the pointer leaves.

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
| Next event          | Calendar panel        | Right click: sync calendars now         |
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

Workspace icons are Nerd Font glyphs chosen by window class in the `icons` list of
`.config/quickshell/bar/Workspaces.qml`; add a line there for a new app. A terminal program
opened by a key, the bar or the launcher has the class `kitty-<program>`, such as `kitty-lf`,
and shows the terminal icon unless it has a line. A key binding sets the class with
`inTerminal` in `.config/hypr/hyprland.lua`.

[`.config/quickshell/README.md`](configs/.config/quickshell/README.md) is a guide to changing
any of this: what is where, how to read QML, and how to add a chip or a panel.

### Displays panel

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

### UI tweaks panel

The UI tweaks tile in quick settings leads to the UI tweaks panel (`panels/TweaksPanel.qml`),
which sets for windows, the bar and its panels alike:

- **Windows**: the gaps between and around them, how round their corners are, and the width
  of their borders, in pixels.
- **Transparency**: of the focused window, the others, the panels and the bar. Light and dark
  share these numbers and [look alike](#transparency-in-light-and-dark): **Light boost** is how
  much further light goes for that. **Solid text** keeps text and pictures out of it, once
  [its plugin](#solid-text) is installed. **Contrast** is what the glass keeps text at.
- **Blur**: on or off, and its size and passes. More passes cost more power.
- **Glass**: on or off, once [its plugin](#glass) is installed. While it is on: how much its
  edges bend what is behind, how wide they are, and how far apart the colours go there. The
  blur settings count with and without it.
- **Animations**: on or off, and their speed. It counts for [everything that moves](#motion).

Blur, glass and animations are off in [power saver mode](#power-mode), and come back after it
as they were.

Changes show at once, count for light and dark alike, and are kept in
`~/.local/state/tweaks.lua`. **Reset** goes back to the defaults, which are in
`.config/hypr/hyprland.lua`. `.config/hypr/tweaks.lua` applies and saves them.

These keys go with it. What the last two change is kept as well:

| Keys                        | Action                                     |
| --------------------------- | ------------------------------------------ |
| Super + Alt + A             | Open or close the panel                    |
| Super + Alt + G             | Gaps and round corners on or off, for now  |
| Super + Alt + E             | Borders on or off, for now                 |
| Super + Alt + O             | Transparency of windows on or off, for now |
| Super + Alt + − / =         | Inner gaps narrower / wider                |
| Super + Alt + Shift + − / = | Outer gaps narrower / wider                |

### Motion

Things move as they do in macOS: off quickly, then a long, soft landing.

- **Windows** settle without a bounce, and keep their speed when something else is asked of
  them on the way.
- **Workspaces** follow three fingers on the touchpad. A short flick is enough, and the
  fingers can turn back.
- **The scratchpad** drops in from above, and goes back up.
- **Panels** can turn round while they open or close.
- **Notifications** slide together when one goes.
- **Lists** give a little at their ends under a touchpad, and settle back.

The curves and springs are in `.config/hypr/hyprland.lua`, and those of the bar in
`.config/quickshell/services/Theme.qml` and `.config/quickshell/windows/Drawer.qml`.

### Transparency in light and dark

At the same opacity, a light window looks far less see-through than a dark one: the eye goes by
how much of the contrast behind it is left, and a light background washes out more of that. So
the numbers in the panel are those of dark, and light gets them to the power of **Light boost**:
20% becomes 30%, and 40% becomes 56%. If light still looks more solid than dark, turn it up.

Text needs the opposite, and most of all in light, where it is dark on wallpapers that are
seldom bright. Three things keep it readable:

- [Solid text](#solid-text): only backgrounds are see-through.
- In light, the glass and the blur brighten what is behind by 10% (`light_brightness` in
  `.config/hypr/tweaks.lua`). That keeps its contrast, so it looks no less see-through.
- Where that is not enough, the glass lays some of the background colour behind the window,
  until text reaches **Contrast**: 3 is the usual least for large text and 4.5 for
  small, and 0 is off.

The last one has a price: above about 30%, light cannot be as see-through as dark and readable
too, and it stays readable. Turn **Contrast** down for more of what is behind.

### Solid text

[Hypr-DarkWindow](https://github.com/micha4w/Hypr-DarkWindow), a plugin for Hyprland, lets a
shader draw the windows. `.config/hypr/solid-text.glsl` makes what has the background colour of
the theme see-through, and leaves text, icons and pictures solid. It works for every app, by
the numbers in the UI tweaks panel. Without the plugin, whole windows are see-through as usual.
Install it once on each machine, and write the colours for it:

```sh
hyprpm add https://github.com/micha4w/Hypr-DarkWindow
hyprpm enable Hypr-DarkWindow
hyprpm reload
theme apply
```

- It goes by colour alone. In dark, the darkest parts of a photo or video in a window are
  see-through too, and in light the lightest. mpv, nsxiv and picture-in-picture are left out,
  as is anything in fullscreen.
- An app that does not take the colours of the theme stays solid where its background is another
  colour.
- `NEAR` and `FAR` in the shader are how far from the background a colour has to be to count
  as content.
- After an update of Hyprland, run `hyprpm update`, as for [glass](#glass).

### Glass

[hyprglass](https://github.com/hyprnux/hyprglass), a plugin for Hyprland, bends what is behind
windows, the bar and its panels at their edges, like the lens in Apple's Liquid Glass. Its
shine is off. Without the plugin they are blurred as usual. Install it once on each machine:

```sh
hyprpm update
hyprpm add https://github.com/hyprnux/hyprglass
hyprpm enable hyprglass
hyprpm reload
```

- It shows only as far as things are see-through: turn up **Transparency** in the UI tweaks
  panel for more of it.
- After an update of Hyprland, run `hyprpm update`. Until then there is no glass, and its
  switch in the panel is faded.
- `hyprctl hyprglass status` tells whether it works, and `hyprctl configerrors` what is wrong
  with its settings.
- Its edges show best with little blur: try a **Size** of 3. Above 100% **Bending**, they
  mirror what is behind.
- It cannot blur as far as Hyprland can. From a size of about 10 with 2 passes, or 5 with 3,
  more makes no difference while it is on.
- **Edge width** is how far the bending reaches from the sides of a window to its middle. It
  ends at 90%, just before the sides meet. The panels and notifications have one width between
  them, as they are drawn together. It stops growing at 29%, where the bending is as close to
  the middle of a small notification.
- It takes more power while something moves behind it.

`.config/hypr/tweaks.lua` applies what is set in the panel. It also has the edge width of
the bar, and the size that the panels count as. The rest of how it looks is under `glass` in `.config/hypr/hyprland.lua`.

### Wallpapers

Super + Alt + W, or the Wallpaper tile in quick settings, opens the wallpapers in
`~/pix/walls` (`panels/WallpaperPanel.qml`), drawn in the colours of the theme. Click one to
see it large, and then **Set wallpaper** or **Cancel**. The switch previews them in light or
dark, and leaves the desktop as it is. To add a wallpaper, put a picture or GIF in the
folder: only new and changed files are drawn when the panel opens.

| Key                                         | In the list                  | While one is large  |
| ------------------------------------------- | ---------------------------- | ------------------- |
| Arrows                                      | Move the selection           | Previous or next    |
| <kbd>Return</kbd>                           | See it large                 | Set it and close    |
| <kbd>R</kbd>                                | See a random one             | Another random one  |
| <kbd>Esc</kbd>                              | Close                        | Back to the list    |

`setbg <picture>` does the same from a terminal, and `setbg <folder>` picks at random. The
choice is kept in `~/.local/state/wallpaper`. `scripts/.local/bin/recolour` makes a light and
a dark version of it from the palette, in `~/.cache/wallpapers`, and `theme` fades to the one
that belongs to the theme. Each version is made from the picture itself: first its lightness is
fitted to the theme, and then its colours to the palette. The pictures are never changed.

Two files named like `city-l.jpg` and `city-d.jpg`, of the same kind, are a pair: the light
and the dark half of one wallpaper, which the list shows once. Their lightness stays as it
is, and their colours move only some of the way to the palette (`PAIR_TINT` in `recolour`).
Good places to find some:

- [Linux Dynamic Wallpapers](https://github.com/saint-13/Linux_Dynamic_Wallpapers): over a
  hundred, with photos from macOS, Windows, Zorin and elementary OS
- [512 Pixels](https://512pixels.net/projects/default-mac-wallpapers-in-5k/): those of every
  macOS, in 6K, with a day and a night one since Mojave
- [ArseniXC on Wallhaven](https://wallhaven.cc/search?q=arsenixc): painted streets, rooms and
  woods, many by day and by night, mostly 1920 wide

### Media panel

Super + Shift + M, or a click on the media module, opens the media panel
(`panels/MediaPanel.qml`). While it is open:

| Key                                         | Action                       |
| ------------------------------------------- | ---------------------------- |
| <kbd>Space</kbd>                            | Play or pause                |
| <kbd>←</kbd> <kbd>→</kbd>                   | Seek 5 seconds               |
| <kbd>P</kbd> <kbd>N</kbd>                   | Previous or next track       |
| <kbd>↑</kbd> <kbd>↓</kbd>                   | Volume                       |
| <kbd>M</kbd>                                | Mute                         |

### Launcher

Super + D opens the launcher (`panels/LauncherPanel.qml`) at the bottom of the focused
monitor, as does resting the pointer on the middle of the screen's bottom edge, except over a
fullscreen window. Opened with the pointer, it closes when the pointer leaves it, unless
something has been typed. Type to search [everything](#searching-everything); what is
launched most comes first, nearest the search field, counted in `~/.local/state/launcher.json`.
<kbd>↑</kbd> <kbd>↓</kbd>, <kbd>Tab</kbd> or Ctrl + J / K move the selection and
<kbd>Return</kbd> launches it. Any other Super key binding, or a change of workspace,
closes the launcher.

Besides apps it has these, listed in `services/Actions.qml`:

- **Panels**: calendar, tasks, media, system, notifications, quick settings, displays,
  wallpapers, UI tweaks, the keybindings and the power menu.
- **Switches**: Bluetooth, night light, do not disturb, mute, the microphone, light or dark,
  the bar, and its place. Each says what it is now and what <kbd>Return</kbd> does, and
  `bluetooth off` finds it only while it is on.
- **Power modes**: Saver, Balanced and Fast.
- **Programs**: screenshots, Wi-Fi, Bluetooth devices, the audio mixer and
  [recording for LibriVox](#recording-for-librivox).
- **The session**: lock, sleep, exit, reboot and power off. The last three ask for a second
  <kbd>Return</kbd>.

- **A specification**: every heading in its PDFs, and its links and folders, once it is
  [set up](#specification).

The eye on the selected app or action, or Ctrl + H, hides it. The eye in the search field, or
Ctrl + Shift + H, includes the hidden ones in the list, struck through, where the same
eye or key shows one again. Their
ids are in `.config/quickshell/hidden-apps`, one per line.

#### Searching everything

Apps, panels and switches come first, then a few of the matching tasks, events, pages of the
[specification](#specification) and files, and a search of the web last. An exclamation mark
lists the tags that leave one kind, and all of it:

| Tag  | Finds                                                                             |
| ---- | --------------------------------------------------------------------------------- |
| `!a` | Apps                                                                              |
| `!s` | Settings: panels, switches, power modes and the session                           |
| `!f` | Files and folders in the home folder, by name, last changed first                 |
| `!t` | Open tasks. The last line adds what is typed to the inbox                         |
| `!p` | Personal tasks, which no other search has. The last line adds one                 |
| `!e` | Events of the coming three months, each once                                      |
| `!d` | The specification, under its own name: its pages, links and folders               |
| `!c` | [Claude](#claude): a chat or session to start with what is typed                  |
| `!w` | The web, with DuckDuckGo                                                          |

A tag can stand anywhere, as in `invoice !f`, and the start of the name does too, as in `!files`.
Tasks and events open in their panels. A folder opens in lf, and a file in
[the program it belongs to](#opening-files). Hidden files, `node_modules` and what git ignores are left out, and so is any
search for files without a word of three letters. `fd` finds them.

To leave out more, list it in `~/.fdignore`, one pattern per line as in a `.gitignore`. `vf`, which
finds a file in Neovim, leaves out the same.

The tags and the web search are at the top of `services/Finds.qml`.

#### Claude

`!c fix the header` offers a new chat or a Claude Code session in the Claude app, which
opens with the words filled in; <kbd>Return</kbd> there sends them. Code can start in any of
the folders in `~/.config/specs/config.toml`, described under [specification](#specification), and
the app asks to confirm the folder. "Claude sessions waiting for you" opens the app's own list of them.
`services/Claude.qml` has the places and their links.

fuzzel draws the menus of the scripts that use
`dmenu`, and is the launcher when Quickshell is not running.

### Opening files

A file opens in the program it belongs to, from lf and from the launcher alike. Text and code open
in Neovim. Word files, spreadsheets, CSV tables, PDFs, web pages and the rest open in the program
that the desktop has for their type, such as LibreOffice, and a notification says so when there is
none. In lf, pictures open in nsxiv, where marking them selects them in lf, and sound plays in the
terminal.

| Key in lf | Opens the selected files in                       |
| --------- | ------------------------------------------------- |
| l or →    | The program they belong to                        |
| o         | The desktop's program for them, whatever they are |
| O         | Neovim, such as for the source of a web page      |

`xdg-mime default org.pwmt.zathura.desktop application/pdf` changes the program for a type. Which
files count as text is in `.local/bin/openfile`.

### Specification

The launcher can search a specification that is published as PDFs, in the releases of a
repository on GitHub. Type part of a heading, or its code, such as `ab-01` or just `ab01` for
"AB-01 · Signing in", and <kbd>Return</kbd> opens zathura at its page. Pages come after the
apps and actions that match, except when a code is typed.

Say which one in `~/.config/specs/config.toml`, which is not in this repo:

```toml
name = "Acme"
repo = "acme/docs"

[[links]]                     # opened in the browser
name = "Acme designs"
url = "https://example.com/designs"
words = "mockups"             # more to find it by
review = true                 # offers a review of it

[[links]]
name = "Plan of the day"
url = "https://example.com/today"
daily = true                  # asks to open it, once each weekday
app = "Plan of the day"       # opens it in this app, by its name in the launcher

[[folders]]                   # opened in a terminal
name = "Acme website"
path = "~/src/website"
```

Every part but `name` can be left out. The launcher reads the file as it opens, and gets the PDFs
the first time, which takes a minute. Until then `!d` says what is missing. `gh` has to be signed in, with `gh auth login`,
to an account that can read the repository.

**A review** is for going through a design with somebody at the same screen. "Review" and the
name of the link in the launcher opens it in a browser window of its own that covers the
screen. Until it is over, no notification shows, the bar stays away, and the night light is
off so that colours are true. Close the window, or choose "End the review", and everything goes
back to how it was. `services/Review.qml` does this.

**A page to start the day with** is the link with `daily`. The first time each weekday that you
log in, open the laptop or come back to it, a notification offers it, and a click opens it in
its `app`, or in a browser window of its own if it has none that is installed. The notification
stays until you click or close it. After that it is in the history of the bell, where a click
still opens the page, and the launcher has it at any time. The launcher shows the app under its
own name and icon, and finds it by the name and `words` of the link too. The bar shows a
checklist for its window. The browser window is one of Zen's blank windows, which hold only
their own page, and so are those of a review and of the LibriVox reader. With Zen's compact mode
on, the sidebar and address bar stay hidden until the pointer goes to the edge.
The day starts at five in the morning. `services/Daily.qml` does this, with `gdbus`, which is part
of `glib2`, to hear the laptop wake up.

The `specs` script (`scripts/.local/bin/specs`) keeps the latest edition in
`~/.local/share/specs`. It looks for a new one every four hours, and says so when it gets one;
"Latest edition" in the launcher looks now. The headings are the bookmarks of the PDFs, so a
document without any is there by its name only.

### Recording for LibriVox

"Record for LibriVox" in the launcher, or `librivox` in a terminal, opens a reader that scrolls
while you speak, with the recorder behind it (`scripts/.local/bin/librivox` and
`.config/librivox/index.html`).

1. **The text**: paste the first post of the project on the LibriVox forum, a link to the text,
   or the words themselves. To go on with the last recording, click it below. What is on the clipboard is filled in already. The forum shows its
   posts only to members, so a link to a post does not work.
   To skip the copying, drag "Record this" from "Getting started", which has the one-minute test too, to the bookmarks of the browser, once: a
   click on it in the forum opens the first post in the reader, through a `librivox:` link.
   For a weekly or fortnightly poem, use the first post: it has the poem in it, which you can
   trim before you read, and the file is named with your initials.
   For a short story, paste its link. One into a magazine at Project Gutenberg opens that story.
   One to a scan at the Internet Archive opens the words that a machine read there, beside the
   pages, to be corrected before you read. A whole list, with lines such as
   `Title - Author | 2,165 wc https://...`, is kept as "Stories to read", which you can search and
   filter by length.
2. **The section**: pick the chapter. The Magic Window of the project says which
   parts make up a section, such as "Sonnets 11-20", and which are unclaimed. When the page asks
   for it, paste its rows, and the section number then picks the parts. The words to read before and after it, the file name and the
   silences come from the post, or else are the usual ones. Check them against the post.
3. **The sound check**: three quiet seconds and a few lines of reading. It says how far to turn the
   gain, and how noisy the room is.
4. **Reading**: <kbd>Space</kbd> records and pauses. The text moves at your pace while you speak,
   waits while you don't, and learns your pace when you scroll it. After a slip,
   <kbd>Backspace</kbd> goes back to the last pause, plays about 8 seconds up to it and records on
   from there. The text follows what is played, and what you read next is dimmed. The last three seconds
   are counted down, and then "Speak" and a red mark say that it is your turn. Press it again while
   it plays to go back further.
   **Pauses that belong in the text** are counted down in the same way: before you begin, after the
   title, between parts and scenes, before the last words, and the silence at the end. It counts from
   when you stop speaking, and lets go as soon as you speak. How long they are comes from the first post,
   where it says so, and can be changed under Details. Otherwise it is 2.5 seconds after a title and between
   parts, as audiobook narrators do, and there is no timer between paragraphs or verses unless you set one.
   To record **one line in the middle** over, pause, click it and choose "Record this line again".
   It plays what it found. Drag its ends, or use <kbd>←</kbd> and <kbd>→</kbd>, with
   <kbd>Shift</kbd> for the end, if they are off. Then read the line. It counts once you choose "Use it", and until then the old one stays.
   To **listen back**, press <kbd>L</kbd> or Listen, or click a line and choose "Listen from here".
   The text follows. Click a line to jump there, or use <kbd>←</kbd> and <kbd>→</kbd> for 5 seconds.
   Where something sounds wrong, <kbd>Backspace</kbd> takes that sentence to record it again, and
   <kbd>M</kbd> only marks it and plays on. "3 marks" then goes through them one after the other.
   Beside the time is how much is left, at the pace of the recording so far. While you read, only
   the text, the time and the button are there. Move the mouse for the rest. The three dots have the pace,
   the size of the text, the characters, the hard words, the sound check and the keys.
   **Hard words** lists old, rare and foreign words and names, and comes up once before you start.
   How they are said comes from Wiktionary, which is sent the words. A note that you add
   shows above the word in the text, in every section of the book.
   **Color the characters** gives the lines of each one a color. It is off until you turn it on. At
   the top are only those who speak around the passage you are in, always in the same order. That
   changes as seldom as it can, mostly between scenes, and the three dots have the whole cast. Who speaks is a
   guess: click a line to put it right, for that paragraph or for all lines of the character.
   **Edit the characters**, in the three dots, is where you rename, add and delete them for the whole book. A
   name that is taken joins the two, and every change can be undone until you close the recorder.
5. **Finish** cleans the sound up, cuts the ends, sets the volume and writes an MP3 as LibriVox
   wants it: 44.1 kHz, mono, 128 kbps constant, 89 dB, without tags. Then it holds the file
   against those rules.

**Cleaning up** repairs clipped peaks, cuts what is below 80 Hz, takes out the hum of the mains
and some of the hiss, and evens out the volume. Light takes 6 dB off the hiss and Strong takes 12.
Compare it with how it was recorded before you choose. **Edit** opens the WAV in Tenacity:
export over the same file, and "Use my edits" makes the MP3 again. The one-minute test, for new
readers, is left as it was recorded, because LibriVox asks for that.

A book has a folder in `~/aud/librivox`, with an MP3 and a WAV for each section. Poems
are together in `poems`, short stories in `stories`, and tests in `tests`. The folder
beside them with the same name has everything that was recorded, retakes too, at 10 MB a minute.

**All recordings**, on the first page, has them by book, and there you begin another section of one.
The bin beside a recording, or "Delete recording" in the three dots of the reader, moves it to the
trash after a question: that folder, and the MP3, the WAV and any project of an editor with the same
name. How words are said and who speaks are shared by the sections of a book, so they stay. A book
without recordings can be deleted there too.

On a Zoom H6, choose Menu → USB → Audio Interface → Multi Track, which has 24 bits where Stereo
Mix has 16. Leave its Lo Cut and its compressor off, and aim for peaks of about −12 dB. The
recorder finds the channel with your voice by itself.

`librivox check FILE` holds any recording against the rules, and `librivox export FILE.wav` makes
the MP3 from one that was recorded or edited elsewhere.

### Power mode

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

### Light and dark

`theme light`, `theme dark` or `theme toggle` switches the whole desktop, as does
Super + Alt + T and the switch in quick settings. Both sets of colours are in
`.config/theme/palette.sh`; run `theme apply` after editing it.

`theme` writes each app's colours to `~/.local/state/theme`, which the configs
include:

- **While running**: Quickshell, Hyprland, kitty, zathura, Neovim, Claude Code, Spotify, GTK
  and Qt apps, LibreOffice, Zen, Thunderbird, and any app or website that follows the desktop's
  colour scheme.
- **When next opened**: fuzzel.

GTK 3 apps take the colours through `adw-gtk-theme`. For Zen, `theme` writes
`userChrome.css`, `userContent.css` and `user.js` into the default profile, which
Zen reads when it starts. The lock screen is dark in both.

LibreOffice takes the colours of its windows from GTK. Its icons are LibreOffice's own Sifr set,
drawn again in the palette by `.config/theme/libreoffice.py`: a light and a dark set, both named
Palette in Tools → Options → Appearance. `theme` switches between them, and turns LibreOffice's
own themes off, as they would cover the colours. The first time, and after editing the palette,
run `theme apply` with LibreOffice closed. The page stays white if you have chosen that in the
same options.

Thunderbird is themed the same way, in its own default profile: restart it after the
first `theme` and after editing the palette. It follows the desktop with its own
default theme. Select that once, in Add-ons and Themes → Themes → System theme — auto.
A message that sets its own colours keeps them in light; in dark, Thunderbird adapts
them, which the switch in the message header turns off. The colours of the window for
writing a message are not sent.

Claude Code in a terminal has a theme of its own, which `theme` writes to
`~/.claude/themes/desktop.json`. Select it once: `/theme` → Desktop.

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

claude.ai takes the colours from `userContent.css` instead, so that designs made there
keep their own. Set Claude's appearance to System, and add claude.ai to the sites that
Dark Reader leaves alone. The colours are laid over Claude's own variables: if an update
renames them, claude.ai goes back to its own look until `palette.sh` is changed to match.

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

The calendar panel shows Nextcloud calendars. vdirsyncer syncs them to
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
hidden from the eye button in the panel are listed in
`.config/khal/hidden-calendars`.

### Tasks

Super + Shift + T, or the tick on the bar, opens the tasks panel
(`panels/TasksPanel.qml`) with Nextcloud's Inbox, Next, Later, Waiting, Scheduled and Someday
lists. Later holds what is committed to but not ready to start. The number on the bar
counts the tasks due today or before.

These lists are for work. The Personal list is apart from them, behind the last button at the
top: its tasks are left out of the contexts, the projects, the number on the bar and the
launcher, which finds them with `!p`. The panel opens on the work lists each time.

- The buttons at the top, or <kbd>Ctrl</kbd> + <kbd>Tab</kbd>, show the tasks by list, by
  context or by project, or the personal ones. Tags that start with @ are contexts and the
  others are projects. A context or project has its tasks from every list, grouped by list.
- <kbd>Tab</kbd> goes to the next list, context or project. Click a tag below the field
  to filter by it.
- <kbd>Ctrl</kbd> + <kbd>F</kbd>, or the magnifier at the top, searches the titles, numbers,
  tags and notes in every list at once, whatever was shown. Work and personal tasks stay apart:
  a switch shows how many each has, and <kbd>Tab</kbd> goes from one to the other.
  <kbd>Return</kbd> selects the first task found, and <kbd>Esc</kbd> goes back to what was shown.
- Type and press <kbd>Return</kbd> to add a task to the list shown, or to Next from a
  context or project. It gets that context or project as a tag, as well as the tags in
  use as filters and any words that start with @. It appears at the top, right below the
  field, and is selected, so <kbd>Ctrl</kbd> + <kbd>Return</kbd> or its pencil adds the
  details. <kbd>Ctrl</kbd> + <kbd>Return</kbd> while typing opens them before it is added.
- New tasks are numbered: T332 for work, P003 in the personal list. A number stays with its
  task in any list.
- Click a task to select it, which shows its whole title and notes. The pencil on it, or on the
  task under the pointer, changes its title, list, tags, priority, date, time and notes, or
  deletes it. So do a right click and, for the selected task, <kbd>Ctrl</kbd> +
  <kbd>Return</kbd>. In there <kbd>Ctrl</kbd> + <kbd>Return</kbd> saves,
  and <kbd>Esc</kbd> goes back. Changes that are not saved stay there when the panel closes.
- <kbd>Ctrl</kbd> + click chooses several tasks, and <kbd>Ctrl</kbd> + <kbd>A</kbd> all those
  shown. The buttons at the top then change or complete them together.
- Click a circle to complete a task, and again to undo that until the panel closes.
  Nothing else moves while the panel is open: ticked tasks stay where they are, and ones that
  come in from elsewhere are last. The next time it opens, the tasks are in order again.
  A task that repeats has to be completed in Thunderbird or Nextcloud.

vdirsyncer keeps the lists in `~/.local/share/tasks`, with the same password and timer as
the calendars. The `tasks` script, which needs `python-icalendar`, reads and changes them:
`tasks` prints the open ones for work, `tasks personal` prints the others, and
`tasks add personal "Buy milk" @Out` adds one. `tasks help` lists the rest. If a task gets a
number that was given to another one elsewhere before the sync, `tasks sync` gives it the
next. If a task was changed both here and on the server between syncs, the server's version
stays.

The daily stand-up page, installed as an app from Claude desktop with full access, runs the
script too. It syncs when it opens and shows the work tasks with their numbers. Changes made to
the page in a browser or on a phone wait until the app is open.

To set up the tasks, after the calendars:

```sh
vdirsyncer discover nextcloud_tasks && tasks sync
```

To add a list, add it to `collections` in `.config/vdirsyncer/config` and to `lists` in
`services/Tasks.qml`, and run `discover` again: until then the timer syncs nothing, not even
the calendars. If a list is emptied on the server, vdirsyncer refuses to empty it here: run
`vdirsyncer sync --force-delete nextcloud_tasks/inbox`.

Super + T, or the arrow at the top of the panel, goes to Planify (`planify`), which
has the rest. Connect it to Nextcloud in its own settings, under Accounts.

### Calendar window

Super + C, or the arrow at the top of the calendar panel, opens Thunderbird's
calendar in a window of its own, or goes to it. Thunderbird cannot do this itself, so it
needs the small add-on in `.config/thunderbird-windows`:

1. Run `thunderbird-window pack ~/thunderbird-windows.xpi`.
2. In Thunderbird, open Add-ons and Themes, choose Install Add-on From File in the
   cogwheel menu, and pick that file.

Thunderbird syncs with Nextcloud by itself: add the calendars there with New Calendar →
On the Network. The window has the class `thunderbird-calendar`. `thunderbird-window tasks`
opens Thunderbird's tasks in the same way, with the class `thunderbird-tasks`.

## Key bindings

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
