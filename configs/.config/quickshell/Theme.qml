pragma Singleton
import QtQuick
import Quickshell

// Palette shared with ~/.config/waybar/style.css and ~/.config/theme/palette.sh,
// with Material 3 shapes and motion.
Singleton {
    readonly property color bg: "#e6131111"
    readonly property color surface: "#1d1a19"
    readonly property color surfaceHi: "#2b2624"
    readonly property color fg: "#ccba9a"
    readonly property color dim: "#7a6f5c"
    readonly property color accent: "#ffb64d"
    readonly property color accentSoft: "#4d453c"    // behind amber glyphs and art
    readonly property color second: "#90c3d5"        // a second reading beside an amber one
    readonly property color red: "#e78284"
    readonly property color green: "#a6d189"
    readonly property color border: "#26ccba9a"
    readonly property color ink: "#131111"

    // Matches Hyprland's unfocused-window border (general.col.inactive_border, border_size).
    readonly property color windowBorder: "#484848"
    readonly property int borderWidth: 2

    // ── Shape and type ──
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int radius: 10         // panels: a window's corner, rounding + border_size in hyprland.lua
    readonly property int radiusInner: 14    // what sits in them
    readonly property int pad: 14
    readonly property int spacing: 10

    // ── Motion: Material's expressive curves ──
    readonly property var spring: [0.38, 1.21, 0.22, 1, 1, 1]        // moves and shapes, 500 ms
    readonly property var springFast: [0.42, 1.67, 0.21, 0.9, 1, 1]  // small ones, 350 ms

    // Bar chips. The bar is `barSize` thick, `barGap` from the screen edge, and
    // keeps `barZone` clear of windows.
    readonly property color chip: "#b3131111"
    readonly property color tile: "#4d453c"
    readonly property int chipRadius: 9
    readonly property int barSize: Mode.vertical ? 30 : 18
    readonly property int barGap: 2
    readonly property int barZone: barSize + 3
}
