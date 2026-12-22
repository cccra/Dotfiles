import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// One received notification. It copies what the notification says, so that it can
// stay in the history after the sender, an action or a click has closed it.
Scope {
    id: root

    property Notification source: null   // null once closed
    property int serial: 0               // the notification's id
    property real time: Date.now()
    property string app: ""
    property string summary: ""
    property string body: ""
    property string icon: ""
    property bool critical: false
    readonly property string key: serial + "-" + first
    property real first: time            // tells apart ids reused after a restart

    property bool toast: false           // on screen now
    property bool seen: false
    property bool hovered: false         // the pointer keeps it on screen
    property bool removed: false         // leaves the history when it closes
    signal changed()                     // the sender replaced its contents
    signal timedOut()
    signal closed()

    function read() {
        app = source.appName;
        summary = Status.plain(source.summary);
        body = Status.plain(source.body);
        critical = source.urgency === NotificationUrgency.Critical;
        icon = iconSource(source.image) || iconSource(source.appIcon);
    }
    function iconSource(p) {
        if (!p) return "";
        if (p.startsWith("/")) return "file://" + p;
        return /^(file|image|https?|qrc):/.test(p) ? p : Quickshell.iconPath(p, true);
    }
    function adopt() { if (source) { serial = source.id; read(); } }
    onSourceChanged: adopt()
    Component.onCompleted: adopt()

    // A click runs the action called "default"; the others get buttons.
    readonly property var _default: source ? source.actions.find(a => a.identifier === "default") || null : null
    readonly property bool clickable: _default !== null
    readonly property var actions: source ? source.actions.filter(a => a.identifier !== "default" && a.text)
                                                          .map(a => ({ text: a.text, run: () => a.invoke() })) : []
    function click() { _default.invoke(); }

    // The sender's own timeout in ms, where 0 means never; otherwise by urgency.
    readonly property int timeout: {
        if (!source) return 0;
        if (source.expireTimeout >= 0) return source.expireTimeout;
        return critical ? 0 : source.urgency === NotificationUrgency.Low ? 5000 : 10000;
    }
    Timer {
        id: timer
        interval: Math.max(1, root.timeout)
        running: root.toast && root.timeout > 0 && !root.hovered
        onTriggered: root.timedOut()
    }

    Connections {
        target: root.source
        function onSummaryChanged() { root._update(); }
        function onBodyChanged() { root._update(); }
        function onImageChanged() { root.read(); }
        function onClosed() {
            // Pictures sent as data go with the notification; its app icon does not.
            if (root.icon.startsWith("image://qsimage")) root.icon = root.iconSource(root.source.appIcon);
            if (root.source.transient) root.removed = true;
            root.source = null;
            root.toast = false;
            root.closed();
        }
    }
    function _update() {
        read();
        time = Date.now();
        if (timer.running) timer.restart();
        changed();
    }
}
