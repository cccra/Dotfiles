import QtQuick
import Quickshell
import Quickshell.Io

// Popup panels for Waybar. Waybar modules open them with
//   qs ipc call panels toggle <calendar|media|system|quick|power>
ShellRoot {
    IpcHandler {
        target: "panels"
        function toggle(name: string): void { Panels.toggle(name); }
        function close(): void { Panels.close(); }
    }

    CalendarPanel {}
    MediaPanel {}
    SystemPanel {}
    QuickPanel {}
    PowerMenu {}
}
