import QtQuick
import Quickshell
import qs.services
import qs.widgets

// Past notifications, the newest first. A click opens one, and the cross removes it.
Panel {
    id: root

    panelWidth: 360
    onShownChanged: if (shown) list.contentY = 0

    PanelHeader {
        title: "󰂚  Notifications"
        IconBtn {
            icon: Notifs.dnd ? "󰂛" : "󰂚"
            highlight: Notifs.dnd
            onClicked: Notifs.toggleDnd()
        }
        IconBtn {
            icon: "󰩹"
            enabled: Notifs.items.length > 0
            onClicked: Notifs.clear()
        }
    }
    Txt {
        visible: Notifs.dnd
        width: parent.width
        text: "Do not disturb" + (Notifs.unseen ? "  ·  " + Notifs.unseen + " held" : "")
        font.pixelSize: Theme.fontSmall
        color: Theme.accent
    }
    EmptyNote {
        visible: Notifs.items.length === 0
        text: "No past notifications"
    }

    Flickable {
        id: list
        visible: Notifs.items.length > 0
        width: parent.width
        height: Math.min(contentHeight, 480)
        contentHeight: column.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: column
            width: parent.width
            spacing: Theme.gap
            Repeater {
                model: ScriptModel {
                    values: Notifs.items
                    objectProp: "key"
                }
                NotificationCard {
                    required property var modelData
                    width: column.width
                    entry: modelData
                    onClicked: Notifs.open(entry)
                    onClosed: Notifs.remove(entry)
                }
            }
        }
    }
}
