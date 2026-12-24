import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// Receives the desktop's notifications (org.freedesktop.Notifications). Each one
// appears as a toast, and stays in the history until it is removed there. The
// history is kept in the runtime directory, which lasts until logout.
Scope {
    id: root

    readonly property int historyLength: 50
    property var items: []               // NotificationEntry, newest first
    readonly property var toasts: items.filter(e => e.toast)
    readonly property int unseen: items.filter(e => !e.seen).length
    property alias dnd: kept.dnd

    PersistentProperties {
        id: kept
        reloadableId: "notifications"
        property bool dnd: false
    }

    readonly property bool listed: Panels.active === "notifications"
    onListedChanged: {
        if (!listed) return;
        for (const e of items) {
            e.seen = true;
            hide(e);
        }
        save();
    }

    // ── The file ──
    FileView {
        id: file
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-notifications.json"
        blockLoading: true
        printErrors: false
    }
    readonly property var stored: ["serial", "first", "time", "app", "summary", "body", "icon", "critical", "seen"]
    property bool _loaded: false
    function load() {
        if (_loaded) return;
        _loaded = true;
        let saved = [];
        try { saved = JSON.parse(file.text()); } catch (e) {}
        items = saved.map(o => track(entryType.createObject(root, o)));
    }
    Component.onCompleted: load()
    function save() { Qt.callLater(write); }     // once for many changes
    function write() {
        file.setText(JSON.stringify(items.map(e => {
            const o = {};
            for (const k of stored) o[k] = e[k];
            return o;
        })));
    }

    // ── Arrivals ──
    NotificationServer {
        keepOnReload: true
        persistenceSupported: true
        bodyMarkupSupported: true        // shown as plain text
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true;
            root.add(n);
        }
    }

    Component {
        id: entryType
        NotificationEntry {}
    }
    function track(entry) {
        entry.changed.connect(() => { root.announce(entry); root.arrange(); });
        entry.timedOut.connect(() => root.hide(entry));
        entry.closed.connect(() => entry.removed ? root.drop(entry) : root.save());
        return entry;
    }
    function add(n) {
        load();
        // After a config reload, open notifications arrive again: rejoin their entries.
        const known = n.lastGeneration ? items.find(e => e.serial === n.id && !e.source) : null;
        if (known) {
            known.source = n;
            return;
        }
        const now = Date.now();
        const entry = track(entryType.createObject(root, { time: now, first: now, source: n }));
        items = [entry, ...items];
        announce(entry);
        arrange();
    }
    function announce(entry) {
        entry.seen = listed;
        entry.toast = !dnd && !listed;
    }
    function arrange() {
        items = items.slice().sort((a, b) => b.time - a.time);
        for (const old of items.slice(historyLength)) remove(old);
        save();
    }
    function drop(entry) {
        if (items.includes(entry)) items = items.filter(e => e !== entry);
        entry.destroy(1000);             // after its toast has faded
        save();
    }

    // Take a toast off the screen; it stays in the history unless it is transient.
    function hide(entry) {
        if (!entry.toast) return;
        entry.toast = false;
        entry.hovered = false;
        if (entry.source && entry.source.transient) entry.source.expire();
    }

    function open(entry) {
        entry.seen = true;
        hide(entry);
        if (entry.clickable) entry.click();
        save();
    }
    function remove(entry) {
        entry.removed = true;
        if (entry.source) entry.source.dismiss();        // comes back through closed()
        else drop(entry);
    }
    function clear() {
        const all = items;
        items = [];
        for (const e of all) remove(e);
    }
    function toggleDnd() {
        dnd = !dnd;
        if (dnd) for (const e of toasts) hide(e);
    }
}
