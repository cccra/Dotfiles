import QtQuick
import Quickshell

// Creates the named panel the first time it is shown, then keeps it.
Loader {
    id: root

    required property string name
    property bool shown: false
    property ShellScreen screen: null
    readonly property string edge: item ? item.edge : "right"
    readonly property int panelWidth: item ? item.panelWidth : 320
    property real stretched: 0           // width of the card, when it is wider than that

    active: false
    onShownChanged: if (shown) active = true
    sourceComponent: ({ calendar: calendar, media: media, system: system, quick: quick, notifications: notifications, launcher: launcher, tasks: tasks })[name]
    onLoaded: {
        item.screen = Qt.binding(() => root.screen);
        item.width = Qt.binding(() => Math.max(root.panelWidth, root.stretched) - 2 * Theme.pad);
        item.shown = Qt.binding(() => root.shown);
    }

    Component { id: calendar; CalendarPanel {} }
    Component { id: media; MediaPanel {} }
    Component { id: system; SystemPanel {} }
    Component { id: quick; QuickPanel {} }
    Component { id: notifications; NotificationPanel {} }
    Component { id: launcher; LauncherPanel {} }
    Component { id: tasks; TasksPanel {} }
}
