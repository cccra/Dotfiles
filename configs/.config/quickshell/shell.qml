import QtQuick
import Quickshell
import Quickshell.Io

// Either popup panels for Waybar, or a whole bar with panels and notifications
// (see Mode.qml and the shellbar script). Waybar modules and keybindings use
//   qs ipc call panels toggle <calendar|tasks|media|system|quick|notifications|launcher|power|keys>
ShellRoot {
    IpcHandler {
        target: "panels"
        function toggle(name: string): void { Panels.toggle(name); }
        function close(): void { Panels.close(); }
    }
    IpcHandler {
        target: "bar"
        function mode(name: string): void { Panels.close(); Mode.hidden = false; Mode.name = name; }
        function gaps(): void { Gaps.refresh(); }
        function toggle(): void { Mode.hidden = !Mode.hidden; }
    }

    LazyLoader {
        active: !Mode.bar
        Scope {
            Variants {
                model: ["calendar", "tasks", "media", "system", "quick", "notifications", "launcher"]
                Popup {
                    required property string modelData
                    name: modelData
                }
            }
            Osd {}
        }
    }

    Variants {
        model: Mode.bar ? Quickshell.screens : []
        BarWindow {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    PowerMenu {}
    KeysOverlay {}
}
