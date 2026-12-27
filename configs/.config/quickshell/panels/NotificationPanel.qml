import QtQuick
import Quickshell
import qs.services
import qs.widgets

// Past notifications, the newest first. A click opens one, and the cross removes it.
Panel {
    id: root

    panelWidth: 360
    onShownChanged: if (shown) list.positionViewAtBeginning()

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

    CardList {
        id: list
        visible: Notifs.items.length > 0
        width: parent.width
        height: Math.min(contentHeight, 480)
        spacing: Theme.gap
        clip: contentHeight > height     // otherwise the last cards would be cut off as they slide up
        model: ScriptModel {
            values: Notifs.items
            objectProp: "key"
        }
        delegate: NotificationCard {
            required property var modelData
            width: list.width
            entry: modelData
            onClicked: Notifs.open(entry)
            onClosed: Notifs.remove(entry)
        }
        SmoothScroll { view: list }
    }
}
