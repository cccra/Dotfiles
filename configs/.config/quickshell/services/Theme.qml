pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The light or dark colours of ~/.config/theme/palette.sh, with Material 3 shapes
// and motion. The `theme` command writes them to a file that is read here, and
// everything fades across when it changes.
Singleton {
    id: root

    readonly property string name: file.name
    function set(name: string): void { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/theme", name]); }

    // ── Colours ──
    component Fade: ColorAnimation { duration: 350; easing.type: Easing.InOutQuad }
    property color bg: Qt.alpha(file.bg, 0.9);          Behavior on bg { Fade {} }
    property color surface: file.surface;               Behavior on surface { Fade {} }
    property color surfaceHi: file.surfaceHi;           Behavior on surfaceHi { Fade {} }
    property color fg: file.fg;                         Behavior on fg { Fade {} }
    property color dim: file.dim;                       Behavior on dim { Fade {} }
    property color accent: file.accent;                 Behavior on accent { Fade {} }          // amber text, icons and lines
    property color accentSoft: file.accentSoft;         Behavior on accentSoft { Fade {} }      // behind amber glyphs and art
    property color second: file.second;                 Behavior on second { Fade {} }          // a second reading beside an amber one
    property color red: file.red;                       Behavior on red { Fade {} }
    property color overRed: file.overRed;                   Behavior on overRed { Fade {} }
    property color green: file.green;                   Behavior on green { Fade {} }
    property color border: Qt.alpha(file.fg, 0.15);     Behavior on border { Fade {} }
    property color scrim: Qt.alpha(file.bg, 0.7);       Behavior on scrim { Fade {} }           // over the whole screen
    readonly property color fill: file.fill             // an amber area, with `ink` on it
    readonly property color ink: file.ink
    readonly property var hues: file.hues              // to tell groups apart, neighbours well distinct

    // Matches Hyprland's unfocused-window border (general.col.inactive_border, border_size).
    property color windowBorder: file.windowBorder;     Behavior on windowBorder { Fade {} }
    readonly property int borderWidth: 2

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/theme/quickshell.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()

        JsonAdapter {
            id: file
            property string name: "dark"
            property color bg: "#131111"
            property real bgAlpha: 0.7
            property color surface: "#1d1a19"
            property color surfaceHi: "#2b2624"
            property color fg: "#ccba9a"
            property color dim: "#7a6f5c"
            property color accent: "#ffb64d"
            property color accentSoft: "#4d453c"
            property color fill: "#ffb64d"
            property color ink: "#131111"
            property color second: "#90c3d5"
            property color red: "#e78284"
            property color overRed: "#131111"
            property color green: "#a6d189"
            property list<string> hues: ["#e78284", "#d3869b", "#ffb64d", "#90c3d5", "#97dcd3", "#a6d189", "#f28534"]
            property color windowBorder: "#484848"
        }
    }

    // ── Shape and type ──
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int radius: 10         // panels: a window's corner, rounding + border_size in hyprland.lua
    readonly property int radiusInner: 14    // what sits in them
    readonly property int pad: 14
    readonly property int spacing: 10
    readonly property int gap: 8             // between cards or tiles of one group
    readonly property int cardPad: 12        // inside a card
    readonly property int control: 28        // icon buttons, and the lines that hold them
    readonly property int small: 10          // secondary text
    readonly property int track: 6           // thickness of bars and sliders
    readonly property int level: BarMode.vertical ? 16 : 12     // thickness of the sliders on the bar
    readonly property int levelRadius: BarMode.vertical ? 7 : 5
    readonly property int handle: 20         // height of a slider's handle

    // ── Motion: Material's expressive curves ──
    readonly property var spring: [0.38, 1.21, 0.22, 1, 1, 1]        // moves and shapes, 500 ms
    readonly property var springFast: [0.42, 1.67, 0.21, 0.9, 1, 1]  // small ones, 350 ms

    // Bar chips. The bar is `barSize` thick, `barGap` from the screen edge, and
    // keeps `barZone` clear of windows. The gap holds the border of an open panel.
    property color chip: Qt.alpha(file.bg, file.bgAlpha);  Behavior on chip { Fade {} }
    readonly property color tile: accentSoft
    readonly property int chipRadius: 9
    readonly property int barSize: BarMode.vertical ? 30 : 18
    readonly property int barGap: borderWidth
    readonly property int barZone: barSize + 3
    readonly property real rest: 0.5           // opacity of what is on the bar while it is not in use
    readonly property int launcherWidth: 420   // and of the screen edge that opens it
}
