pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The open tasks of the Nextcloud lists, read and changed by the `tasks` script in
// the files that vdirsyncer syncs. A change shows at once and is synced soon after.
Singleton {
    id: root

    readonly property string script: Quickshell.env("HOME") + "/.local/bin/tasks"
    readonly property var lists: ["inbox", "next", "waiting", "scheduled", "someday"]

    property var open: []                // [{ id, list, title, notes, tags, due, priority, created }]
    property var ticked: ({})            // id -> task completed while the panel is open, so it can be undone
    property bool loaded: false
    property string error: ""            // of the last change or sync
    readonly property bool syncing: syncProc.running

    // Open and ticked tasks, in order: due first, then by priority, then the newest.
    readonly property var all: [...open.filter(t => !ticked[t.id]), ...Object.values(ticked)]
        .sort((a, b) => (a.due || "9").localeCompare(b.due || "9") || a.priority - b.priority || b.created.localeCompare(a.created))
    readonly property var byId: all.reduce((map, t) => { map[t.id] = t; return map; }, {})

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }
    readonly property string today: Qt.formatDate(clock.date, "yyyy-MM-dd")
    // Due today or before.
    readonly property var pressing: open.filter(t => !ticked[t.id] && isPressing(t))
    function isPressing(task: var): bool { return task.due !== "" && task.due.slice(0, 10) <= today; }
    function count(list: string): int { return open.filter(t => t.list === list && !ticked[t.id]).length; }

    function add(list: string, title: string, tags: var): void { change(["add", list, title, ...tags]); }
    function toggle(task: var): void {
        const now = Object.assign({}, ticked), undo = task.id in now;
        if (undo) {
            delete now[task.id];
            open = [...open.filter(t => t.id !== task.id), task];
        } else {
            now[task.id] = task;
        }
        ticked = now;
        change([undo ? "undo" : "done", task.id]);
    }
    // Let go of the ticked tasks, once they can no longer be seen.
    function settle(): void {
        open = open.filter(t => !ticked[t.id]);
        ticked = {};
    }

    // ── Changes run one at a time, and are read back after the last ──
    property var queue: []
    function change(args: var): void {
        error = "";
        queue = [...queue, args];
        next();
    }
    function next(): void {
        if (changeProc.running) return;
        if (!queue.length) {
            refresh();
            soon.restart();
            return;
        }
        changeProc.command = [script, ...queue[0]];
        queue = queue.slice(1);
        changeProc.running = true;
    }
    Process {
        id: changeProc
        stderr: StdioCollector { id: changeError }
        onExited: code => {
            if (code) {
                root.error = changeError.text.trim();
                root.ticked = {};        // what is read back is what holds
            }
            Qt.callLater(root.next);
        }
    }

    // ── Reading ──
    function refresh(): void {
        if (changeProc.running || queue.length) return;      // it follows the changes
        listProc.running = false;
        listProc.running = true;
    }
    Process {
        id: listProc
        command: [root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (changeProc.running || root.queue.length) return;
                try { root.open = JSON.parse(text); } catch (e) { return; }
                root.loaded = true;
            }
        }
    }

    // ── Syncing ──
    function sync(): void {
        soon.stop();
        if (syncProc.running) soon.restart();
        else syncProc.running = true;
    }
    Process {
        id: syncProc
        command: [root.script, "sync"]
        stderr: StdioCollector { id: syncError }
        onExited: code => {
            if (code) root.error = "Not synced: " + syncError.text.trim().split("\n")[0].replace(/^\w+: /, "");
            else if (root.error.startsWith("Not synced")) root.error = "";
            root.refresh();
        }
    }
    Timer {
        id: soon
        interval: 2000
        onTriggered: root.sync()
    }
    // For the count on the bar. vdirsyncer.timer brings in changes made elsewhere.
    Timer {
        running: Mode.bar
        interval: 300000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
