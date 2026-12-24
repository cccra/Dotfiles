pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Hyprland's outer gaps, so the bar and its panels line up with tiled windows.
// The gap keybindings in hyprland.lua ask for a re-read.
Singleton {
    id: root

    property int top: 3
    property int right: 3
    property int bottom: 3
    property int left: 3
    // The same in bar terms: beside the bar's two ends, and between bar and windows.
    readonly property int start: BarMode.vertical ? top : left
    readonly property int end: BarMode.vertical ? bottom : right
    readonly property int near: BarMode.vertical ? left : top

    function refresh() { proc.running = true; }
    Component.onCompleted: refresh()
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded") root.refresh(); }
    }
    Process {
        id: proc
        command: ["hyprctl", "-j", "getoption", "general:gaps_out"]
        stdout: StdioCollector {
            onStreamFinished: {
                const css = (Status.parse(text).css || "").split(" ").map(Number);
                if (css.length === 4 && !css.some(isNaN)) [root.top, root.right, root.bottom, root.left] = css;
            }
        }
    }
}
