import QtQuick
import qs.services

// How many notifications have not been seen. A right click turns do not disturb on or off.
BarChip {
    id: root

    alert: Notifs.unseen > 0 && !Notifs.dnd

    BarItem {
        icon: Notifs.dnd ? "󰂛" : Notifs.unseen ? "󰂚" : "󰂜"
        label: Notifs.unseen || ""
        color: Notifs.dnd ? Theme.dim : Notifs.unseen ? Theme.accent : Theme.fg
        tip: (Notifs.dnd ? "Do not disturb" : "Notifications") + "\nleft: history   right: do not disturb"
        onClicked: root.togglePanel("notifications")
        onRightClicked: Notifs.toggleDnd()
    }
}
