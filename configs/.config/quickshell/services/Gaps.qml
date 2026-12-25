pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Hyprland's outer gaps, so the bar and its panels line up with tiled windows.
// hypr/tweaks.lua has them read again when they change.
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

    // Not while they are dragged in the UI tweaks panel, which would move away from under
    // the pointer.
    function refresh() {
        if (!Tweaks.held) gapsProcess.running = true;
    }
    Component.onCompleted: refresh()
    Connections {
        target: Tweaks
        function onHeldChanged() { root.refresh(); }
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded") root.refresh();
        }
    }
    Process {
        id: gapsProcess
        command: ["hyprctl", "-j", "getoption", "general:gaps_out"]
        stdout: StdioCollector {
            onStreamFinished: {
                // Four numbers, as in CSS: "3 3 3 3".
                const gaps = (Utils.parseJson(text).css || "").split(" ").map(Number);
                if (gaps.length !== 4 || gaps.some(isNaN)) return;
                [root.top, root.right, root.bottom, root.left] = gaps;
            }
        }
    }
}
