import QtQuick
import Quickshell
import Quickshell.Io

// dunst's history, read while a panel that shows it is open. Opening an entry
// brings it back on screen, with its actions. dunst keeps the last
// `history_length` notifications (~/.config/dunst/dunstrc).
Scope {
    id: root

    property var items: []
    readonly property var toasts: []
    property int unseen: 0               // held back by do not disturb
    property bool dnd: false
    property string _last: ""

    readonly property bool watched: Panels.active === "notifications" || Panels.active === "quick"
    function refresh() { if (!histProc.running) histProc.running = true; }
    Timer {
        interval: 2000
        running: root.watched
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    function iconSource(p) {
        if (!p) return "";
        return p.startsWith("/") ? "file://" + p : Quickshell.iconPath(p, true);
    }

    Process {
        id: histProc
        command: ["sh", "-c", "dunstctl is-paused; dunstctl count waiting; cut -d. -f1 /proc/uptime; dunstctl history"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                const json = lines.slice(3).join("\n");
                root.dnd = lines[0].trim() === "true";
                root.unseen = Number(lines[1]) || 0;
                // Rebuilding the list resets hover state, so skip it when nothing changed.
                if (json === root._last) return;
                let history;
                try {
                    history = JSON.parse(json).data[0];
                } catch (e) {
                    return;              // dunst is not running
                }
                root._last = json;
                const boot = Date.now() - Number(lines[2]) * 1000;
                root.items = history.map(n => ({
                    key: n.id.data, app: n.appname.data, icon: root.iconSource(n.icon_path.data),
                    summary: Status.plain(n.summary.data), body: Status.plain(n.body.data),
                    time: boot + n.timestamp.data / 1000,       // microseconds since boot
                    critical: n.urgency.data === "CRITICAL", clickable: true, actions: []
                }));
            }
        }
    }

    Process {
        id: action
        onExited: root.refresh()
    }
    function _act(cmd) {
        if (action.running) return;
        action.command = cmd;
        action.running = true;
    }
    function open(entry) { _act(["dunstctl", "history-pop", String(entry.key)]); }
    function remove(entry) { _act(["dunstctl", "history-rm", String(entry.key)]); }
    function clear() { _act(["dunstctl", "history-clear"]); }
    function toggleDnd() {
        dnd = !dnd;
        _act([Status.scripts + "/toggle.sh", "dnd", "toggle"]);
    }
}
