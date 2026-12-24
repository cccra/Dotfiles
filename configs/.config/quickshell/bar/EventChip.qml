import QtQuick
import qs.services

// The next calendar event, while one is near. A right click syncs the calendars.
BarChip {
    id: root

    visible: Calendar.nextEvent !== ""

    BarItem {
        icon: "󰃭"
        // Down the left there is room for the time only.
        label: BarMode.vertical ? Calendar.nextEvent.split(" ")[0].replace(":", "\n") : Calendar.nextEvent
        color: Theme.accent
        tip: Calendar.nextEventTip
        onClicked: root.togglePanel("calendar")
        onRightClicked: Calendar.sync()
    }
}
