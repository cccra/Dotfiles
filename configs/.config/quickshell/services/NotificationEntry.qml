import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// One received notification. It copies what the notification says, so that it can
// stay in the history after the sender, an action or a click has closed it.
Scope {
    id: root

    property Notification source: null   // null once closed

    property int serial: 0               // the notification's id
    property real first: time            // tells apart ids that are used again after a restart
    readonly property string key: serial + "-" + first

    property real time: Date.now()       // in ms since 1970
    property string app: ""
    property string summary: ""
    property string body: ""
    property string icon: ""             // where the picture is, as a URL
    property bool critical: false
    property string link: ""             // what a click opens, for one of the shell's own

    property bool toast: false           // on the screen now
    property bool seen: false
    property bool removed: false         // leaves the history when it closes

    // Once out of the history, it stays until the last card that shows it has faded. While the
    // screen is off nothing is drawn, so that can take as long as the screen is off.
    property bool dropped: false
    property int cards: 0                // how many show it, which they keep count of
    readonly property bool _unused: dropped && cards === 0
    on_UnusedChanged: if (_unused) destroy()

    signal changed()                     // the sender replaced its contents
    signal timedOut()
    signal closed()

    // ── Actions ──
    // A click runs the one called "default"; the others get buttons.
    readonly property var _default: source?.actions.find(action => action.identifier === "default") ?? null
    readonly property bool clickable: _default !== null || link !== ""
    function click() {
        if (_default) return _run(_default);
        Commands.page(link);
    }
    // The program may want to come forward for it.
    function _run(action: var) {
        Attention.expect([source.desktopEntry, app]);
        action.invoke();
    }
    readonly property var actions: {     // [{ text, run() }]
        if (!source) return [];
        return source.actions
            .filter(action => action.identifier !== "default" && action.text)
            .map(action => ({ text: action.text, run: () => _run(action) }));
    }

    // ── How long the toast stays ──
    // As long as the sender asks for, in ms, where 0 means until it is closed. Otherwise
    // it depends on how urgent it is. This counts from when it came, also while the pointer
    // keeps it there: once the pointer leaves, it stays only a moment longer.
    readonly property int timeout: {
        if (!source) return 0;
        if (source.expireTimeout >= 0) return source.expireTimeout;
        if (critical) return 0;
        return source.urgency === NotificationUrgency.Low ? 5000 : 10000;
    }
    readonly property int _moment: 2500
    readonly property bool _held: Notifs.held.includes(root)
    property real _left: 0               // when the pointer did
    on_HeldChanged: {
        if (!_held) _left = Date.now();
        _count();
    }
    onToastChanged: _count()
    onTimeChanged: _count()
    onTimeoutChanged: _count()
    function _count() {
        timer.stop();
        if (!toast || timeout <= 0 || _held) return;
        timer.interval = Math.max(1, time + timeout - Date.now(), _left + _moment - Date.now());
        timer.start();
    }
    Timer {
        id: timer
        onTriggered: root.timedOut()
    }

    // ── Copying from the source ──
    Component.onCompleted: _adopt()
    onSourceChanged: _adopt()
    function _adopt() {
        if (!source) return;
        serial = source.id;
        _read();
    }
    function _read() {
        app = source.appName;
        summary = Utils.plainText(source.summary);
        body = Utils.plainText(source.body);
        critical = source.urgency === NotificationUrgency.Critical;
        icon = _iconUrl(source.image) || _iconUrl(source.appIcon);
    }
    // A picture can be a file, a URL or the name of an icon.
    function _iconUrl(picture: string): string {
        if (!picture) return "";
        if (picture.startsWith("/")) return "file://" + picture;
        return /^(file|image|https?|qrc):/.test(picture) ? picture : Quickshell.iconPath(picture, true);
    }

    Connections {
        target: root.source
        function onSummaryChanged() { root._update(); }
        function onBodyChanged() { root._update(); }
        function onImageChanged() { root._read(); }
        function onClosed() {
            // A picture that was sent along goes with the notification. The program's icon does not.
            if (root.icon.startsWith("image://qsimage")) root.icon = root._iconUrl(root.source.appIcon);
            if (root.source.transient) root.removed = true;
            root.source = null;
            root.toast = false;
            root.closed();
        }
    }
    function _update() {
        _read();
        time = Date.now();
        changed();
    }
}
