pragma Singleton
import QtQuick
import Quickshell

// Notifications, from whichever program receives them: dunst alongside Waybar,
// Quickshell itself with its own bar.
//
// Entries, newest first, have: key, app, summary, body, icon (URL), time (ms
// since the epoch), critical, clickable, and actions ([{text, run()}]).
Singleton {
    id: root

    readonly property var backend: server.item || dunst.item
    readonly property var items: backend ? backend.items : []
    readonly property var toasts: backend ? backend.toasts : []      // on screen now
    readonly property int unseen: backend ? backend.unseen : 0
    readonly property bool dnd: backend ? backend.dnd : false        // do not disturb

    // The monitor that shows the toasts: the focused one when the first appears.
    property ShellScreen screen: null
    readonly property bool toasting: toasts.length > 0
    onToastingChanged: if (toasting) screen = Panels.focusedScreen()

    function open(entry) { backend.open(entry); }        // a click on it
    function remove(entry) { backend.remove(entry); }
    function hide(entry) { backend.hide(entry); }        // take its toast off the screen
    function clear() { backend.clear(); }
    function toggleDnd() { backend.toggleDnd(); }

    LazyLoader { id: server; active: Mode.bar; NotificationStore {} }
    LazyLoader { id: dunst; active: !Mode.bar; DunstHistory {} }
}
