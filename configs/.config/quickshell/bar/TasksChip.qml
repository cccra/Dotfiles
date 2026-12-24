import QtQuick
import qs.services

// How many tasks are due today or before.
BarChip {
    id: root

    readonly property int count: Tasks.pressing.length
    alert: count > 0

    BarItem {
        icon: "󰄲"
        label: root.count || ""
        color: root.count ? Theme.accent : Theme.fg
        tip: root.count ? "Due:\n" + Tasks.pressing.slice(0, 8).map(task => task.title).join("\n") : "Tasks"
        onClicked: root.togglePanel("tasks")
    }
}
