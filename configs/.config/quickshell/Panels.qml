pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Which panel is open, and on which monitor. At most one panel is open at a time.
Singleton {
    id: root

    property string active: ""
    readonly property bool overlay: active === "power" || active === "keys"   // covers the screen, apart from the bar
    property ShellScreen screen: Quickshell.screens[0]

    // Clicking a Waybar module while its own panel is open first dismisses the
    // panel (focus grab lost), then delivers the click's toggle. Remembering the
    // dismissal lets that toggle act as "close" instead of reopening.
    property string _dismissed: ""
    property ShellScreen _dismissedOn: null
    property real _dismissedAt: 0

    // Open on the focused monitor, or close wherever it is open.
    function toggle(name: string) {
        toggleOn(name, active === name ? screen : focusedScreen());
    }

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
        const mon = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++)
            if (screens[i].name === mon) return screens[i];
        return screens[0];
    }

    function close() {
        active = "";
    }

    function dismiss(name: string) {
        if (active !== name) return;
        _dismissed = name;
        _dismissedOn = screen;
        _dismissedAt = Date.now();
        active = "";
    }

    // Run a shell command outside Quickshell's process tree.
    function run(cmd: string) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }
}
