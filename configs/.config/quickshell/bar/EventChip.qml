import QtQuick
import qs.services

// The next calendar event, while one is near. A click shows it whole in the calendar panel,
// and a right click syncs the calendars.
BarChip {
    id: root

    readonly property var event: Calendar.next

    visible: event !== null

    BarItem {
        icon: "󰃭"
        // Down the left there is room for the time only.
        label: !root.event ? ""
             : BarMode.vertical ? root.event.time.replace(":", "\n")
             : root.event.time + " " + [...root.event.title].slice(0, 28).join("")
        color: Theme.accent
        tip: Calendar.soonTip
        onClicked: {
            root.togglePanel("calendar");
            if (root.bar.openPanel === "calendar") Calendar.asked = root.event.key;
        }
        onRightClicked: Calendar.sync()
    }
}
