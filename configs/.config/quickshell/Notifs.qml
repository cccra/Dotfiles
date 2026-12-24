pragma Singleton
import QtQuick
import Quickshell

// Notifications, for the bar, the panels and the toasts. NotificationStore receives
// and keeps them.
//
// Entries, newest first, have: key, app, summary, body, icon (URL), time (ms
// since the epoch), critical, clickable, and actions ([{text, run()}]).
Singleton {
    id: root

    readonly property var items: store.items
    readonly property var toasts: store.toasts           // on screen now
    readonly property int unseen: store.unseen
    readonly property bool dnd: store.dnd                // do not disturb

    // The monitor that shows the toasts: the focused one when the first appears.
    property ShellScreen screen: null
    readonly property bool toasting: toasts.length > 0
    onToastingChanged: if (toasting) screen = Panels.focusedScreen()

    // For their ages.
    readonly property date now: clock.date
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    function open(entry) { store.open(entry); }          // a click on it
    function remove(entry) { store.remove(entry); }
    function hide(entry) { store.hide(entry); }          // take its toast off the screen
    function clear() { store.clear(); }
    function toggleDnd() { store.toggleDnd(); }

    NotificationStore { id: store }
}
