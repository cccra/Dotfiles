import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.windows

// Quickshell starts here. README.md, beside this file, says what is where and how to
// change it.
ShellRoot {
    // ── On every monitor: the bar, with its panels and notifications ──
    Variants {
        model: Quickshell.screens
        BarWindow {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    // ── In the middle of the screen ──
    PowerMenu {}
    KeysOverlay {}

    // ── In the background ──
    MainsPower {}
    Component.onCompleted: Daily.check()     // a service starts when it is first used

    // ── What other programs can ask for ──
    // `qs ipc call panels toggle media` calls toggle("media") of the first one. The
    // keybindings in hyprland.lua and the shellbar script use these.
    IpcHandler {
        target: "panels"
        // calendar, tasks, media, system, quick, displays, tweaks, wallpapers, notifications, launcher, power or keys
        function toggle(name: string): void {
            Panels.toggle(name);
        }
        function close(): void {
            Panels.close();
        }
    }
    IpcHandler {
        target: "levels"
        // volume or brightness, and 1 or -1: a key asked it to go up or down from where it can't,
        // and whether that is the same press, still held
        function push(name: string, direction: int, held: bool): void {
            (name === "volume" ? Audio : Brightness).pushed(direction, held);
        }
    }
    IpcHandler {
        target: "toggles"
        // nightlight, bluetooth or dnd
        function flip(name: string): void {
            if (name === "dnd") Osd.flipDnd();
            else Toggles.toggle(name);
        }
    }
    IpcHandler {
        target: "bar"
        // top or left
        function mode(name: string): void {
            Panels.close();
            BarMode.hidden = false;
            BarMode.name = name;
        }
        function toggle(): void {
            BarMode.hidden = !BarMode.hidden;
        }
        // After a change of the gaps around windows.
        function gaps(): void {
            Gaps.refresh();
        }
    }
}
