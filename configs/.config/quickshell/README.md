# The bar and its panels

This folder is a [Quickshell](https://quickshell.org) config: files in QML, a language that
describes what is on the screen, with bits of JavaScript for what happens. Quickshell
starts at `shell.qml` and loads the rest from there.

**Save a file and the running shell picks it up**, within a second. If there is a mistake in
it, a message says where, and the bar stays as it was until you have fixed it. So nothing here
is dangerous to try, and `git diff` shows what you changed.

- [First changes](#first-changes)
- [What is where](#what-is-where)
- [How to read QML](#how-to-read-qml)
- [How the files are written](#how-the-files-are-written)
- [Recipes](#recipes)
- [When it does not work](#when-it-does-not-work)

## First changes

Each takes one line. Save after each, and look at the bar.

1. **The clock.** In `bar/ClockChip.qml`, change `HH:mm  ddd dd` to `HH:mm  d MMMM`.
2. **The size of text.** In `services/Theme.qml`, change `fontSize` from 12 to 14, and open
   a panel. Everything that uses `Theme.fontSize` follows.
3. **The order of the bar.** In `bar/Bar.qml`, under "Start", move the line `TasksChip { … }`
   to before `ClockChip { … }`.
4. **A mistake.** In `bar/ClockChip.qml`, take out the last `}`. The message goes from the
   file that Quickshell started with to the one with the mistake, so its last line is the one
   to read: `bar/ClockChip.qml[19:1]` is line 19, character 1. Put the `}` back.

## What is where

| Folder      | What is in it                                                                |
| ----------- | ---------------------------------------------------------------------------- |
| `bar/`      | The bar. `Bar.qml` places the chips, and each `…Chip.qml` is one group on it. |
| `panels/`   | What opens from it. Each `…Panel.qml` is one, and the rest are parts of them. |
| `windows/`  | The windows that hold all this, how panels grow, notifications as they arrive, the power menu, and the hints and the list of keys. |
| `widgets/`  | Building blocks without a subject: text, buttons, sliders, rings.            |
| `services/` | What the shell knows and does, without anything to see: colours, volume, battery, tasks. |
| `scripts/`  | Shell scripts that the services run.                                         |

To change…

| …                                                  | look in                                        |
| -------------------------------------------------- | ---------------------------------------------- |
| sizes, spacing, fonts, movement                    | `services/Theme.qml`                           |
| gaps, corners, borders, shadows, transparency, blur, speed | the UI tweaks panel; its defaults are in `hypr/hyprland.lua` |
| how a drop shadow fades out                        | `windows/Shadow.qml`, and `render_power` in `hypr/hyprland.lua` for windows |
| how glass bends                                    | the UI tweaks panel, and in `hypr/tweaks.lua` `panel_side` for the panels, and `bar_edge` for the bar, its tooltips and the volume and brightness readout |
| how light matches dark, and how solid text is      | the UI tweaks panel; `drawn` in `hypr/tweaks.lua`, and `hypr/solid-text.glsl` |
| the colours of glass, and how bright its light gets | `lens` and `top_most` in `hypr/tweaks.lua`, and `glass` in `hypr/hyprland.lua` |
| colours                                            | `~/.config/theme/palette.sh`, then `theme apply` |
| what is on the bar, and in which order             | `bar/Bar.qml`                                  |
| one thing on the bar: icon, label, tooltip, clicks | its chip in `bar/`                             |
| the icon of an app's windows                       | `icons` in `bar/Workspaces.qml`                |
| the tiles in quick settings                        | `panels/QuickPanel.qml`                        |
| what can be set for a monitor                      | `panels/DisplaysPanel.qml`                     |
| how monitor changes are applied and saved          | `services/Displays.qml`, `hypr/displays.lua`   |
| what is in the UI tweaks panel                     | `panels/TweaksPanel.qml`, and `services/Tweaks.qml` and `hypr/tweaks.lua` for a new setting |
| the folder of wallpapers                           | `folder` in `services/Wallpapers.qml`          |
| the programs that open, such as the mixer          | `services/Commands.qml`                        |
| the power mode on mains power                      | `services/MainsPower.qml`                      |
| what the keys do, and the hints while Super is held | `hypr/hyprland.lua`; `services/Hints.qml` and `windows/HintsCard.qml` show them |
| what the power menu offers                         | `session` in `services/Commands.qml`           |
| what the launcher has besides apps                 | `services/Actions.qml`                         |
| what else the launcher finds, and its tags such as `!f` | `services/Finds.qml`, and `search` in `services/Apps.qml` |
| what a design review hides                         | `services/Review.qml`                          |
| when the page to start the day with is offered     | `services/Daily.qml`                           |
| the pages of a specification in the launcher       | `services/Specs.qml`, and the `specs` script   |
| where `!c` can start Claude                        | `services/Claude.qml`                          |
| which window a clicked notification brings forward | `services/Attention.qml`                       |
| how long a notification stays                      | `timeout` in `services/NotificationEntry.qml`  |

Leave these for later. They work out shapes and movement, and are the hardest to follow:
`windows/Drawer.qml`, `bar/BarSlider.qml`, `widgets/SmoothScroll.qml`.

## How to read QML

A file describes one thing, and its name is the name of that thing: `widgets/Tile.qml` is
what `Tile { … }` makes elsewhere.

```qml
import QtQuick                  // rectangles, text, timers
import qs.services              // the files in services/
import qs.widgets               // the files in widgets/

Rectangle {
    id: root                    // a name for it, for use in this file only

    property int count: 0       // a property of its own

    width: label.width + 16     // properties that every rectangle has
    height: 24
    color: mouse.containsMouse ? Theme.surfaceHi : Theme.surface

    Txt {                       // a thing inside it
        id: label
        anchors.centerIn: parent
        text: "Clicked " + root.count + " times"
    }
    ClickArea {
        id: mouse
        onClicked: root.count = root.count + 1       // what to do when it is clicked
    }
}
```

**`name: value` is a rule that keeps holding.** The text above says what `count` is, so it
changes whenever `count` does. Nobody has to tell it to. This is called a *binding*, and it is
the main idea of QML: say what depends on what, and change as little as possible by hand.

**`name = value` changes something once.** It belongs in what happens on a click or a key. It
also ends the rule that the property had, which is a common surprise.

**`on…` says what to do when something happens.** That is a *signal*, such as `clicked`, handled
in `onClicked`. Every property has one too: `onCountChanged` runs when `count` changes.

**A capital letter with a dot is a service; with braces it is a new thing.** There is one
`Theme`, and any file can read `Theme.accent`. `Tile { … }` makes a tile, every time it is
written. Services start with `pragma Singleton`.

**Where things go.** `Column` and `Row` put what is in them one after the other. `anchors` tie
an edge to another edge: `anchors.right: parent.right`. Otherwise, `x` and `y` count from the
top left corner of the parent.

**One for each.** A `Repeater` makes a thing for each entry of its `model`, and in that thing
the entry is `modelData`. `Tags.qml` is a short example.

JavaScript that you will meet often:

| Written                             | Means                                                     |
| ----------------------------------- | --------------------------------------------------------- |
| `wet ? "rain" : "sun"`              | "rain" if `wet` is true, otherwise "sun"                  |
| `player?.title ?? "None"`           | the title, or "None" when there is no player or title     |
| `name \|\| "None"`                  | the name, or "None" when it is empty                      |
| `tasks.filter(task => task.due)`    | only the tasks for which the part after `=>` holds        |
| `tasks.map(task => task.title)`     | the title of each task                                    |
| `` `Hello ${name}` ``               | text with a value in it                                   |

## How the files are written

They all go in the same order, so you know where to look:

1. a comment that says what the thing is for,
2. its properties and signals, which are how other files use it,
3. what it does: functions and timers,
4. what you see.

- The outermost thing always has the id `root`, so `root.` is always something of this file.
- A name that starts with `_` is only for use in its own file.
- The bar can be at the top or on the left. `BarMode.vertical` is true on the left.
- Down the left there can be too little room for everything. `bar.tight` is true then, for
  each monitor by itself, and chips leave out what matters least.
- How long a movement takes is written as `Theme.time(200)`, in ms, so that it follows the
  speed in the UI tweaks panel.
- Chips and panels only show things and ask for changes. How to read the battery or add a task
  is in a service.

## Recipes

### Add something to the bar

Make `bar/HelloChip.qml`:

```qml
import QtQuick
import qs.services

// Counts clicks.
BarChip {
    id: root

    property int count: 0

    BarItem {
        icon: "󰋑"
        label: root.count
        color: root.count > 5 ? Theme.accent : Theme.fg
        tip: "Clicked " + root.count + " times"
        onClicked: root.count = root.count + 1
        onRightClicked: Commands.run("notify-send Hello")
    }
}
```

and place it in `bar/Bar.qml`, in one of the strips:

```qml
        HelloChip { id: hello; bar: root }
```

Icons are characters of the Nerd Font: search for them on
[nerdfonts.com](https://www.nerdfonts.com/cheat-sheet) and copy one.

### Add a panel

Make `panels/HelloPanel.qml`:

```qml
import QtQuick
import qs.services
import qs.widgets

// Says hello.
Panel {
    id: root

    panelWidth: 260

    PanelHeader { title: "Hello" }
    Txt {
        width: parent.width
        text: "The battery is at " + Battery.percent + "%."
        wrapMode: Text.Wrap
    }
}
```

Give it a name, in the list of panels in `windows/BarWindow.qml`:

```qml
            PanelCard { window: root; name: "hello"; page: HelloPanel {} }
```

Say which chip it grows from, in `panelChips` in `bar/Bar.qml`:

```qml
        hello: [hello],
```

A panel that another one leads to can share the card of that one, which then glides from one
to the other: the `PanelCard` of `quick` lists `displays` and `tweaks` in `next`. In such a
panel, `PanelHeader { title: "Displays"; backTo: "quick" }` has the way back.

Then open it from that chip, with `onClicked: root.togglePanel("hello")`, or from a terminal
or a keybinding, with `qs ipc call panels toggle hello`.

### Add a tile to quick settings

In `panels/QuickPanel.qml`, copy a `Tile { … }` and change it. For a program, add a line to
`services/Commands.qml`, such as `function files() { run("thunar"); }`, and use it with
`onClicked: root.launch(Commands.files)`.

### Add something to the launcher

In `services/Actions.qml`, add an `Action { … }` to one of the lists, such as `_programs`:

```qml
        Action {
            key: "files"
            name: "Files"
            icon: "󰉋"
            words: "folders thunar"
            onRun: Commands.files()
        }
```

The `words` find it too. A switch is a `SwitchAction`, with `on` saying whether it is on, and a
panel is a `PanelAction`, with the name of the panel.

### Show what a program prints

Make a service. This one is `services/Kernel.qml`:

```qml
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The version of Linux that is running.
Singleton {
    id: root

    property string version: ""

    Process {
        running: true                    // start it straight away
        command: ["uname", "-r"]
        stdout: StdioCollector {
            onStreamFinished: root.version = text.trim()
        }
    }
}
```

`Kernel.version` is now there for every chip and panel. `services/Toggles.qml` shows how to ask
again every so often. Running a program costs far more than anything else here, so ask as
rarely as you can, or only while someone is looking.

## When it does not work

- Nothing changed after saving: save again. Quickshell can miss one that comes right after
  another.
- `qs log` prints what the shell has said, and `qs log -f` keeps printing. Mistakes have the
  file and the line in them.
- `console.log("count is", root.count)` in a function or after `on…:` prints there too.
- `… is not defined`, or `… is not a type`: a folder is missing from the `import` lines, or a
  name is misspelt.
- `Cannot read property 'x' of null`: something is not there yet, or no longer. Use `?.`.
- `Binding loop detected`: two rules depend on each other, often a size on what is inside it.
- Something does not show: is it `visible`, does it have a `width` and `height`, and is its
  parent visible?
- An id is found before a property of the same name, so do not call an id `text` or `width`.
- To start over: `qs kill`, then `shellbar start`.
- To undo your changes to a file: `git restore <file>`.

**Have Neovim complete names and mark mistakes.** Run
`touch ~/.config/quickshell/.qmlls.ini` once, which the running shell fills in. The Neovim
config here does the rest, in `lua/configs/lspconfig.lua`. If every `import qs.…` is marked as
a mistake, that file is missing.

Not all that it marks is wrong, as it does not know everything about Quickshell. The message
after saving is the one that counts.

**To look things up:** [what Quickshell adds](https://quickshell.org/docs/v0.3.0/types/) (windows,
processes, media players, Hyprland), [its own introduction](https://quickshell.org/docs/v0.3.0/guide/),
and [what QML itself has](https://doc.qt.io/qt-6/qmltypes.html) (`Rectangle`, `Column`, `Timer`).
