pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// Receives the notifications of all programs, and keeps them. Each one appears as a
// toast, and stays in the history until it is removed there. The history is a file in
// the runtime folder, which lasts until logout. NotificationEntry is one of them.
Singleton {
    id: root

    readonly property int historyLength: 50

    property var items: []               // of NotificationEntry, newest first
    // On the screen now. When all of them go, they go at once.
    readonly property var toasts: _hidingAll ? [] : items.filter(entry => entry.toast)
    property var held: []                // those that the pointer keeps there, which Toasts knows
    readonly property int unseen: items.filter(entry => !entry.seen).length

    property alias dnd: kept.dnd         // do not disturb: no toasts
    PersistentProperties {               // outlasts a reload of the shell
        id: kept
        reloadableId: "notifications"
        property bool dnd: false
    }

    // The monitor that shows the toasts: the focused one when the first appears.
    property ShellScreen screen: null
    readonly property bool toasting: toasts.length > 0
    onToastingChanged: if (toasting) screen = Panels.focusedScreen()

    // The time to the minute, for their ages.
    readonly property date now: clock.date
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ── What a click can do ──
    function open(entry: var) {
        entry.seen = true;
        hide(entry);
        if (entry.clickable) entry.click();
        _save();
    }
    // Take its toast off the screen. It stays in the history, unless its program asked
    // for it to be forgotten.
    function hide(entry: var) {
        if (!entry.toast) return;
        entry.toast = false;
        if (entry.source && entry.source.transient) entry.source.expire();
    }
    property bool _hidingAll: false
    function hideAll() {
        const all = toasts;
        _hidingAll = true;
        for (const entry of all) hide(entry);
        _hidingAll = false;
    }
    // The same, because someone has seen it.
    function dismiss(entry: var) {
        entry.seen = true;
        hide(entry);
        _save();
    }
    function dismissAll() {
        for (const entry of toasts) entry.seen = true;
        hideAll();
        _save();
    }
    function remove(entry: var) {
        entry.removed = true;
        if (entry.source) entry.source.dismiss();            // ends in `closed`, in _track
        else _drop(entry);
    }
    function clear() {
        const all = items;
        items = [];
        for (const entry of all) remove(entry);
    }
    function toggleDnd() {
        dnd = !dnd;
        if (dnd) hideAll();
    }

    // Opening the history marks all of them as seen.
    readonly property bool _listed: Panels.active === "notifications"
    on_ListedChanged: {
        if (!_listed) return;
        for (const entry of items) entry.seen = true;
        hideAll();
        _save();
    }

    // ── Arrivals ──
    NotificationServer {
        keepOnReload: true
        persistenceSupported: true
        bodyMarkupSupported: true        // shown as plain text
        actionsSupported: true
        imageSupported: true
        onNotification: notification => {
            notification.tracked = true;
            root._add(notification);
        }
    }
    Component {
        id: entryType
        NotificationEntry {}
    }

    function _add(notification: Notification) {
        _load();
        // After a reload of the shell, open notifications arrive again: rejoin their entries.
        const known = notification.lastGeneration
            ? items.find(entry => entry.serial === notification.id && !entry.source) : null;
        if (known) {
            known.source = notification;
            return;
        }
        _enter({ source: notification });
    }
    // One of the shell's own, which stays on the screen until it is clicked or closed. A click
    // opens the link in its app or a browser window, also after a restart of the shell.
    function offer(app: string, summary: string, body: string, link: string) {
        _load();
        _enter({ app, summary, body, link });
    }
    function _enter(values: var) {
        const now = Date.now();
        const entry = _track(entryType.createObject(root, Object.assign({ time: now, first: now }, values)));
        items = [entry, ...items];
        _announce(entry);
        _arrange();
    }
    function _track(entry: var): var {
        entry.changed.connect(() => {
            _announce(entry);
            _arrange();
        });
        entry.timedOut.connect(() => hide(entry));
        entry.closed.connect(() => entry.removed ? _drop(entry) : _save());
        return entry;
    }
    function _announce(entry: var) {
        entry.seen = _listed;
        entry.toast = !dnd && !_listed;
    }
    function _arrange() {
        items = [...items].sort((a, b) => b.time - a.time);
        for (const old of items.slice(historyLength)) remove(old);
        _save();
    }
    function _drop(entry: var) {
        if (items.includes(entry)) items = items.filter(other => other !== entry);
        entry.dropped = true;
        _save();
    }

    // ── The history file ──
    readonly property var _stored: ["serial", "first", "time", "app", "summary", "body", "icon", "critical", "seen", "link"]

    FileView {
        id: file
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-notifications.json"
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: _load()

    property bool _loaded: false
    function _load() {
        if (_loaded) return;
        _loaded = true;
        let saved = [];
        try {
            saved = JSON.parse(file.text());
        } catch (error) {}               // no file yet
        items = saved.map(values => _track(entryType.createObject(root, values)));
    }
    // Many changes at once are written once.
    function _save() {
        Qt.callLater(_write);
    }
    function _write() {
        file.setText(JSON.stringify(items.map(entry => {
            const values = {};
            for (const name of _stored) values[name] = entry[name];
            return values;
        })));
    }
}
