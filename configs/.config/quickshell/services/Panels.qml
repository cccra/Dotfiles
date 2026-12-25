pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Which panel is open, and on which monitor. At most one is open at a time:
//   calendar, tasks, media, system, quick, displays, tweaks, wallpapers, notifications or launcher   (panels/)
//   power or keys, which cover the screen                              (windows/)
Singleton {
    id: root

    property string active: ""           // its name, or "" while all are closed
    readonly property bool overlay: active === "power" || active === "keys"
    property ShellScreen screen: Quickshell.screens[0]

    // A click or key that toggles the open panel can dismiss it first, with the
    // toggle arriving after. Remembering the dismissal lets that toggle act as
    // "close" instead of reopening.
    property string _dismissed: ""
    property ShellScreen _dismissedOn: null
    property real _dismissedAt: 0

    // Open on the focused monitor, or close wherever it is open.
    function toggle(name: string) {
        toggleOn(name, active === name ? screen : focusedScreen());
    }

    // The same, on the given monitor.
    function toggleOn(name: string, target: ShellScreen) {
        if (active === name && screen === target) {
            active = "";
            return;
        }
        if (name === _dismissed && target === _dismissedOn && Date.now() - _dismissedAt < 400) {
            _dismissed = "";
            return;
        }
        screen = target;
        active = name;
    }

    function focusedScreen(): ShellScreen {
        const name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        return Quickshell.screens.find(screen => screen.name === name) || Quickshell.screens[0];
    }

    function close() {
        active = "";
    }

    // When its monitor goes, an open panel moves to one that is left.
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (!Quickshell.screens.includes(root.screen)) root.screen = root.focusedScreen() || null;
        }
    }

    // Close it because of a click or key outside it.
    function dismiss(name: string) {
        if (active !== name) return;
        _dismissed = name;
        _dismissedOn = screen;
        _dismissedAt = Date.now();
        active = "";
    }
}
