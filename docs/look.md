# How it looks

[← README](../README.md)

## Light and dark

![Zen, Neovim, zathura and Planify switching to light and back](images/light-dark.gif)

`theme light`, `theme dark` or `theme toggle` switches the whole desktop, as does
Super + Alt + T and the switch in quick settings. Both sets of colours are in
`.config/theme/palette.sh`; run `theme apply` after editing it.

`theme` writes each app's colours to `~/.local/state/theme`, which the configs
include:

- **While running**: Quickshell, Hyprland, kitty, zathura, Neovim, Claude Code, Spotify, GTK
  and Qt apps, LibreOffice, Zen, Thunderbird, Logseq, and any app or website that follows the desktop's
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

Logseq gets the colours as a theme plugin named Palette, which `theme` writes to
`~/.logseq/plugins/palette`. Set it up once, after restarting Logseq: choose Palette under
··· → Themes, press <kbd>T</kbd> <kbd>T</kbd> for the other of light and dark, choose it there
too, and then set Settings → General → Theme to system. Restart Logseq after editing the
palette. Its other plugins keep their own colours, and so do the dots of the graph view.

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

lichess.org takes them from `userContent.css` too, over the variables of the Prettier
Lichess extension and Lichess's own, so it is themed with or without the extension. Set
Lichess's background to Device theme, and add lichess.org to the sites that Dark Reader
leaves alone. Colours picked in the extension no longer show. The [LiChess
Tools](https://siderite.dev/LiChessTools/) extension is themed too, but for the colours that
tell its lines and comments apart. Pieces are cream and dark brown in light and dark,
whichever set you pick, and the squares are [see-through](#solid-text), unless Prettier
Lichess is set to Lichess's own board.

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

## Wallpapers

![The wallpapers panel](images/wallpapers.jpg)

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

## Motion

![Sliding to another workspace and back](images/workspaces.gif)

Things move as they do in macOS: off quickly, then a long, soft landing.

- **Windows** settle without a bounce, and keep their speed when something else is asked of
  them on the way.
- **Workspaces** follow three fingers on the touchpad along the bar, and the windows in one
  follow them across it. A short flick is enough, and the fingers can turn back. Windows slide
  out of sight at the edge of the bar.
- **The scratchpad** drops in from above, and goes back up.
- **Panels** can turn round while they open or close.
- **Notifications** slide together when one goes.
- **Lists** give a little at their ends under a touchpad, and settle back.

The curves and springs are in `.config/hypr/hyprland.lua`, and those of the bar in
`.config/quickshell/services/Theme.qml` and `.config/quickshell/windows/Drawer.qml`.

## Drop shadow

It is off until you turn it on in the UI tweaks panel, and then lies under windows, panels,
notifications, the volume and brightness readout, the key hints, and the power menu. The bar and
its tooltips have none.

- Nothing of it is drawn under the window or panel itself, so see-through ones get no darker.
- That of a panel comes just before the panel reaches its full size, drawn only once so
  that it does not slow the movement. As the panel closes, its shadow goes with it and fades out.
- Between tiled windows there is only the gap to see it in, and the rest falls on the windows
  beside it. The focused window is on top, so its shadow falls on the others.

Hyprland draws those of windows, and `.config/quickshell/windows/Shadow.qml` draws the same for
the rest. `render_power` in `.config/hypr/hyprland.lua` is how it fades out: change it in both.

## Transparency in light and dark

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

## Solid text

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
- While the desktop switches between light and dark, text is as see-through as its window, for a
  few seconds. Programs change one by one, and one that still had the other background would be
  drawn solid until it did.
- Windows with lichess.org in their title have a shader of their own, `solid-pieces.glsl`. It
  tells pieces from squares by `pieces` and `squares` in the `hyprland` part of `palette.sh`: a
  square must not be a shade of the pieces. A study can lose the title when you change chapter:
  then the board is drawn like any other content until the page is loaded again.
- `NEAR` and `FAR` in the shader are how far from the background a colour has to be to count
  as content.
- After an update of Hyprland, run `hyprpm update`, as for [glass](#glass).

## Glass

![A window of glass dragged over a rock, with more transparency and less blur than the defaults](images/glass.gif)

[hyprglass](https://github.com/hyprnux/hyprglass), a plugin for Hyprland, bends what is behind
windows, the bar and its panels at their edges, like the lens in Apple's Liquid Glass.
Without the plugin they are blurred as usual. Install it once on each machine:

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
- **Top light**, **Glow** and **Bright rim** put light on the edges, and are off by default. It is
  behind the window, so it shows more with more transparency. **Contrast** does not make up for
  it: on very see-through windows, light text near a bright edge gets harder to read.
- It takes more power while something moves behind it. The bar follows what is drawn in the windows
  beside it only twice a second while it has just the wallpaper behind it, which costs next to nothing.

`.config/hypr/tweaks.lua` applies what is set in the panel. It also has the edge width of
the bar, the size that the panels count as, and where the glass ends on their corners. The rest
of how it looks is under `glass` in `.config/hypr/hyprland.lua`.
