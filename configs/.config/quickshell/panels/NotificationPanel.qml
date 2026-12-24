import QtQuick
import Quickshell
import qs.services
import qs.widgets

// Past notifications, newest first. Click one to open it; the cross removes it.
Panel {
    id: panel
    edge: "right"
    panelWidth: 360

    onShownChanged: if (shown) list.contentY = 0

    // ── Header ──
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
        color: Theme.accent
        font.pixelSize: 10
    }

    Txt {
        visible: Notifs.items.length === 0
        width: parent.width
        height: 60
        horizontalAlignment: Text.AlignHCenter
        text: "No past notifications"
        color: Theme.dim
    }

    // ── List ──
    Flickable {
        id: list
        visible: Notifs.items.length > 0
        width: parent.width
        height: Math.min(contentHeight, 480)
        contentHeight: rows.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: rows
            width: parent.width
            spacing: Theme.gap

            Repeater {
                model: ScriptModel {
                    values: Notifs.items
                    objectProp: "key"
                }
                NotificationCard {
                    required property var modelData
                    width: rows.width
                    entry: modelData
                    onClicked: Notifs.open(entry)
                    onClosed: Notifs.remove(entry)
                }
            }
        }
    }
}
