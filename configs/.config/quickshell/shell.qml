import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.windows

// The bar, with its panels and notifications, on every monitor. The shellbar script
// moves and hides it. Keybindings use
//   qs ipc call panels toggle <calendar|tasks|media|system|quick|notifications|launcher|power|keys>
ShellRoot {
    IpcHandler {
        target: "panels"
        function toggle(name: string): void { Panels.toggle(name); }
        function close(): void { Panels.close(); }
    }
    IpcHandler {
        target: "toggles"
        function flip(name: string): void { Toggles.toggle(name); }     // nightlight | bluetooth
    }
    IpcHandler {
        target: "bar"
        function mode(name: string): void { Panels.close(); BarMode.hidden = false; BarMode.name = name; }
        function gaps(): void { Gaps.refresh(); }
        function toggle(): void { BarMode.hidden = !BarMode.hidden; }
    }

    Variants {
        model: Quickshell.screens
        BarWindow {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    PowerMenu {}
    KeysOverlay {}
}
