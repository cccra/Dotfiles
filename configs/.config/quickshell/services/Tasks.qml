pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The open tasks of the Nextcloud lists, read and changed by the `tasks` script in
// the files that vdirsyncer syncs. A change shows at once and is synced soon after.
Singleton {
    id: root

    readonly property string script: Utils.home + "/.local/bin/tasks"
    // The lists for work. The personal one is apart from them: its tasks show only where
    // they are asked for, and never among the others or in the count on the bar.
    readonly property var lists: ["inbox", "next", "later", "waiting", "scheduled", "someday"]
    readonly property string personalList: "personal"

    property var open: []                // [{ id, list, title, notes, tags, due, priority, created }]
    property var ticked: ({})            // id -> task completed while the panel is open, so it can be undone
    property bool loaded: false
    property string error: ""            // of the last change or sync
    readonly property bool syncing: syncProcess.running

    // Open and ticked tasks, in order: due first, then by priority, then the newest.
    readonly property var all: {
        const tasks = [...open.filter(task => !ticked[task.id]), ...Object.values(ticked)];
        return tasks.sort((a, b) => (a.due || "9").localeCompare(b.due || "9")
                                    || a.priority - b.priority
                                    || b.created.localeCompare(a.created));
    }
    readonly property var work: all.filter(task => task.list !== personalList)
    readonly property var personal: all.filter(task => task.list === personalList)
    readonly property var byId: {
        const map = {};
        for (const task of all) map[task.id] = task;
        return map;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }
    readonly property string today: Qt.formatDate(clock.date, "yyyy-MM-dd")
    // Due today or before.
    function isPressing(task: var): bool {
        return task.due !== "" && task.due.slice(0, 10) <= today;
    }
    readonly property var pressing: work.filter(task => !ticked[task.id] && isPressing(task))

    property string asked: ""            // the id of one that the panel is to show as it opens

    // ── What the panel does ──
    function add(list: string, title: string, tags: var) {
        _change(["add", list, title, ...tags]);
    }
    // Complete a task, or undo that.
    function toggle(task: var) {
        const now = Object.assign({}, ticked);
        const undo = task.id in now;
        if (undo) {
            delete now[task.id];
            open = [...open.filter(other => other.id !== task.id), task];
        } else {
            now[task.id] = task;
        }
        ticked = now;
        _change([undo ? "undo" : "done", task.id]);
    }
    // Let go of the ticked tasks, once they can no longer be seen.
    function settle() {
        open = open.filter(task => !ticked[task.id]);
        ticked = {};
    }

    // ── Changes run one at a time, and are read back after the last ──
    property var _queue: []              // of arguments for the script
    readonly property bool _changing: changeProcess.running || _queue.length > 0

    function _change(args: var) {
        error = "";
        _queue = [..._queue, args];
        _next();
    }
    function _next() {
        if (changeProcess.running) return;
        if (!_queue.length) {
            refresh();
            syncSoon.restart();
            return;
        }
        changeProcess.command = [script, ..._queue[0]];
        _queue = _queue.slice(1);
        changeProcess.running = true;
    }
    Process {
        id: changeProcess
        stderr: StdioCollector { id: changeError }
        onExited: code => {
            if (code) {
                root.error = changeError.text.trim();
                root.ticked = {};        // what is read back is what holds
            }
            Qt.callLater(root._next);
        }
    }

    // ── Reading ──
    function refresh() {
        if (_changing) return;           // it follows the changes
        listProcess.running = false;
        listProcess.running = true;
    }
    Process {
        id: listProcess
        command: [root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root._changing) return;
                try {
                    root.open = JSON.parse(text);
                } catch (error) {
                    return;
                }
                root.loaded = true;
            }
        }
    }
    // For the count on the bar. vdirsyncer.timer brings in changes made elsewhere.
    Timer {
        running: true
        interval: 300000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    // ── Syncing ──
    function sync() {
        syncSoon.stop();
        if (syncProcess.running) syncSoon.restart();
        else syncProcess.running = true;
    }
    Timer {
        id: syncSoon
        interval: 2000
        onTriggered: root.sync()
    }
    Process {
        id: syncProcess
        command: [root.script, "sync"]
        stderr: StdioCollector { id: syncError }
        onExited: code => {
            if (code) root.error = "Not synced: " + syncError.text.trim().split("\n")[0].replace(/^\w+: /, "");
            else if (root.error.startsWith("Not synced")) root.error = "";
            root.refresh();
        }
    }
}
