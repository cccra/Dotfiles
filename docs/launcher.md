# The launcher

[← README](../README.md)

![The launcher opening, and finding what is typed](images/launcher.gif)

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
  [recording for LibriVox](librivox.md).
- **The session**: lock, sleep, exit, reboot and power off. The last three ask for a second
  <kbd>Return</kbd>.

- **A specification**: every heading in its PDFs, and its links and folders, once it is
  [set up](#specification).

The eye on the selected app or action, or Ctrl + H, hides it. The eye in the search field, or
Ctrl + Shift + H, includes the hidden ones in the list, struck through, where the same
eye or key shows one again. Their
ids are in `.config/quickshell/hidden-apps`, one per line.

## Searching everything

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

## Claude

`!c fix the header` offers a new chat or a Claude Code session in the Claude app, which
opens with the words filled in; <kbd>Return</kbd> there sends them. Code can start in any of
the folders in `~/.config/specs/config.toml`, described under [specification](#specification), and
the app asks to confirm the folder. "Claude sessions waiting for you" opens the app's own list of them.
`services/Claude.qml` has the places and their links.

fuzzel draws the menus of the scripts that use
`dmenu`, and is the launcher when Quickshell is not running.

## Opening files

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

## Specification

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
