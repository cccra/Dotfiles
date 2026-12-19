pragma Singleton
import QtQuick
import Quickshell

// Palette shared with ~/.config/waybar/style.css.
Singleton {
    readonly property color bg: "#e6131111"
    readonly property color surface: "#1d1a19"
    readonly property color surfaceHi: "#2b2624"
    readonly property color fg: "#ccba9a"
    readonly property color dim: "#7a6f5c"
    readonly property color accent: "#ffb64d"
    readonly property color red: "#e78284"
    readonly property color green: "#a6d189"
    readonly property color border: "#26ccba9a"
    readonly property color ink: "#131111"

    // Matches Hyprland's unfocused-window border (general.col.inactive_border, border_size).
    readonly property color windowBorder: "#484848"
    readonly property int borderWidth: 2

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int radius: 10
    readonly property int pad: 14
    readonly property int spacing: 10
}
