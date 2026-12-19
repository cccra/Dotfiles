pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Which panel is open, and on which monitor. At most one panel is open at a time.
Singleton {
    id: root

    property string active: ""
    property ShellScreen screen: Quickshell.screens[0]

    // Clicking a Waybar module while its own panel is open first dismisses the
    // panel (focus grab lost), then delivers the click's toggle. Remembering the
    // dismissal lets that toggle act as "close" instead of reopening.
    property string _dismissed: ""
    property real _dismissedAt: 0

    function toggle(name: string) {
        if (active === name) {
            active = "";
            return;
        }
        if (name === _dismissed && Date.now() - _dismissedAt < 400) {
            _dismissed = "";
            return;
        }
        const mon = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        const screens = Quickshell.screens;
        let target = screens[0];
        for (let i = 0; i < screens.length; i++)
            if (screens[i].name === mon) target = screens[i];
        screen = target;
        active = name;
    }

    function close() {
        active = "";
    }

    function dismiss(name: string) {
        if (active !== name) return;
        _dismissed = name;
        _dismissedAt = Date.now();
        active = "";
    }

    // Run a shell command outside Quickshell's process tree.
    function run(cmd: string) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }
}
