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
    property var added: []               // the ids of those made here while the panel is open, the last one first
    property var arrived: []             // and of those that came from elsewhere meanwhile
    signal landed(id: string)            // one that was made here is among the tasks now
    property bool loaded: false
    property string error: ""            // of the last change or sync
    readonly property bool syncing: syncProcess.running

    // The name of its file, which stays the same in another list.
    function _fileOf(id: string): string {
        return id.slice(id.indexOf("/") + 1);
    }

    // Open and ticked tasks, in order: due first, then by priority, then the newest. Many
    // were made in the same minute, and the id keeps those in one order. While the panel is
    // open each stays where it is, so that a click never lands on another one: one that is made
    // here goes before them all, and one from elsewhere after them.
    readonly property var all: {
        const tasks = [...open.filter(task => !ticked[task.id]), ...Object.values(ticked)];
        const last = Object.keys(_places).length;
        const place = task => _places[_fileOf(task.id)]
            ?? (added.includes(task.id) ? added.indexOf(task.id) - added.length : last);
        return tasks.sort((a, b) => place(a) - place(b)
                                    || (a.due || "9").localeCompare(b.due || "9")
                                    || a.priority - b.priority
                                    || b.created.localeCompare(a.created)
                                    || a.id.localeCompare(b.id));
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
    // The day that many days from today, as "2026-12-24".
    function dayIn(days: int): string {
        const [year, month, date] = today.split("-").map(Number);
        return Qt.formatDate(new Date(year, month - 1, date + days), "yyyy-MM-dd");
    }
    // Such as "Tomorrow 14:00", "Friday" or "24 Dec 2027".
    function dueText(due: string): string {
        if (!due) return "";
        const day = new Date(due.slice(0, 10) + "T00:00");
        const now = new Date(today + "T00:00");
        const days = Math.round((day - now) / 86400000);
        const sameYear = day.getFullYear() === now.getFullYear();
        const name = days === 0 ? "Today"
            : days === 1 ? "Tomorrow"
            : days === -1 ? "Yesterday"
            : days > 1 && days < 7 ? Qt.formatDate(day, "dddd")
            : Qt.formatDate(day, sameYear ? "ddd d MMM" : "d MMM yyyy");
        const time = due.slice(11);
        return time ? name + " " + time : name;
    }
    // "high", "medium", "low", or "none", from a priority of 1 to 10.
    function priorityName(priority: int): string {
        return priority < 5 ? "high" : priority === 5 ? "medium" : priority < 10 ? "low" : "none";
    }
    // Whether the title, with its number, the tags or the notes have all of these words. Case
    // and accents make no difference.
    function matches(task: var, words: string): bool {
        const text = _plain([task.title, ...task.tags, task.notes].join(" "));
        return _plain(words).split(/\s+/).every(word => text.includes(word));
    }
    function _plain(text: string): string {
        return text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
    }
    // The number that a title starts with, such as "[T218] ", or "".
    function numberOf(title: string): string {
        return (title.match(/^\s*\[[TP]\d+\]\s*/) || [""])[0];
    }
    // The tags of these tasks, and `others`: contexts first, and the most used of each first.
    function tagsOf(tasks: var, others = []): var {
        const uses = {};
        for (const tag of others) uses[tag] = 0;
        for (const task of tasks) {
            for (const tag of task.tags) uses[tag] = (uses[tag] || 0) + 1;
        }
        return Object.keys(uses).sort((a, b) => b.startsWith("@") - a.startsWith("@")
                                                || uses[b] - uses[a]
                                                || a.localeCompare(b));
    }
    // A tag that was typed, written like the one in use if there is one.
    function asKnown(typed: string): string {
        return tagsOf(all).find(tag => tag.toLowerCase() === typed.toLowerCase()) || typed;
    }
    readonly property var pressing: work.filter(task => !ticked[task.id] && isPressing(task))

    property string asked: ""            // the id of one that the panel is to show as it opens

    // ── What the panel does ──
    function add(list: string, title: string, tags: var) {
        create({ list: list, title: title, tag: tags });
    }
    // Add one with more to it: { list, title, notes, tag, due, priority }.
    function create(fields: var) {
        _change(["new", JSON.stringify(fields)]);
    }
    // Change tasks: { list, title, notes, tag, untag, due, priority }, with only what changes.
    // `tag` and `untag` are the tags to add and to take off.
    function edit(tasks: var, changes: var) {
        const files = tasks.map(task => _fileOf(task.id));
        open = open.map(task => files.includes(_fileOf(task.id)) ? _edited(task, changes) : task);
        _change(["edit", JSON.stringify(changes), ...tasks.map(task => task.id)]);
    }
    // The task as it will be read back.
    function _edited(task: var, changes: var): var {
        const next = Object.assign({}, task);
        for (const field of ["notes", "due", "list"]) {
            if (field in changes) next[field] = changes[field];
        }
        if ("title" in changes) next.title = numberOf(task.title) + changes.title;
        if ("priority" in changes) next.priority = changes.priority || 10;
        const kept = task.tags.filter(tag => !(changes.untag || []).includes(tag));
        next.tags = [...new Set([...kept, ...(changes.tag || [])])];
        next.id = next.list + "/" + _fileOf(task.id);
        return next;
    }
    function remove(tasks: var) {
        const files = tasks.map(task => _fileOf(task.id));
        open = open.filter(task => !files.includes(_fileOf(task.id)));
        // A new task can get the number of the last one, and so its file.
        const places = Object.assign({}, _places);
        for (const file of files) delete places[file];
        _places = places;
        _change(["delete", ...tasks.map(task => task.id)]);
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

    // ── Keeping them in place while the panel is open ──
    readonly property bool _watched: Panels.active === "tasks"
    property var _places: ({})           // file -> its place, and none while the panel is closed
    on_WatchedChanged: {
        if (_watched) return _keepPlaces();
        // Let go of the ticked tasks, now that they can no longer be seen.
        open = open.filter(task => !ticked[task.id]);
        ticked = {};
        added = [];
        arrived = [];
        _places = {};
    }
    function _keepPlaces() {
        const places = {};
        all.forEach((task, place) => places[_fileOf(task.id)] = place);
        _places = places;
    }
    // Take in what was read.
    function _take(tasks: var) {
        if (!_watched) {
            open = tasks;
            return;
        }
        const ids = tasks.map(task => task.id);
        const fresh = ids.filter(id => !(_fileOf(id) in _places));
        const mine = added.find(id => fresh.includes(id));
        if (loaded) arrived = [...arrived, ...fresh.filter(id => !added.includes(id))];
        // One that is gone was completed, here or elsewhere, and stays as a ticked one. One
        // that is in another list now was moved.
        const files = ids.map(_fileOf);
        const gone = all.filter(task => !files.includes(_fileOf(task.id)));
        open = [...tasks, ...gone];
        const now = {};
        for (const task of gone) now[task.id] = task;
        ticked = now;
        _keepPlaces();
        if (mine) landed(mine);
    }

    // ── Changes run one at a time, and are read back after the last ──
    property var _queue: []              // of arguments for the script
    property bool _changing: false       // until they are all done

    function _change(args: var) {
        error = "";
        _changing = true;
        _queue = [..._queue, args];
        _next();
    }
    function _next() {
        if (changeProcess.running) return;
        if (!_queue.length) {
            _changing = false;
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
        stdout: StdioCollector { id: changeOutput }      // the id of a new task
        stderr: StdioCollector { id: changeError }
        onExited: code => {
            if (code) root.error = changeError.text.trim();      // what is read back is what holds
            else if (command[1] === "new" && root._watched) root.added = [changeOutput.text.trim(), ...root.added];
            Qt.callLater(root._next);
        }
    }

    // ── Reading ──
    property bool _outdated: false       // what is being read now, so it is read again
    function refresh() {
        if (_changing) return;           // it follows the changes
        if (listProcess.running) _outdated = true;
        else listProcess.running = true;
    }
    Process {
        id: listProcess
        command: [root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root._changing || root._outdated) return;
                let tasks;
                try {
                    tasks = JSON.parse(text);
                } catch (error) {
                    return;
                }
                root._take(tasks);
                root.loaded = true;
            }
        }
        onExited: {                      // after what it printed
            if (!root._outdated) return;
            root._outdated = false;
            Qt.callLater(root.refresh);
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
