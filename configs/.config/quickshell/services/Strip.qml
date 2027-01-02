pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// The order of a workspace's windows in its strip, which hypr/hyprland.lua lays across the bar.
// Hyprland lists windows in no order of place, so this goes by where they are.
Singleton {
    id: root

    // Those that float are not in the strip, and come last.
    function ordered(windows: var): var {
        const [along, across] = BarMode.name === "left" ? [0, 1] : [1, 0];
        const places = new Map(windows.map(window => [window, window.lastIpcObject]));
        return [...windows].sort((a, b) => {
            const [one, other] = [places.get(a), places.get(b)];
            if (!one?.at || !other?.at) return (one?.at ? 0 : 1) - (other?.at ? 0 : 1);
            return one.floating - other.floating
                || one.at[along] - other.at[along]
                || one.at[across] - other.at[across];
        });
    }

    // Asked for again once what moves them is done. "strip" comes from hyprland.lua, for moves
    // that Hyprland has no event for.
    readonly property var _moves: ["openwindow", "movewindowv2", "changefloatingmode", "activewindowv2", "configreloaded"]
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (root._moves.includes(event.name) || event.name === "custom" && event.data === "strip") asking.restart();
        }
    }
    Connections {
        target: BarMode
        function onNameChanged() { asking.restart(); }
    }
    Timer {
        id: asking
        interval: 50
        onTriggered: Hyprland.refreshToplevels()
    }
    Component.onCompleted: Hyprland.refreshToplevels()
}
