import QtQuick
import qs.services

// Quick settings, and under the pointer the switches that are used most.
BarChip {
    id: root

    pending: more.pending
    out: more.out
    most: more.most

    // Another program can change the switches, so look every few seconds while they show.
    Timer {
        running: more.open
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: Toggles.check()
    }

    Reveal {
        id: more
        open: root.hovered

        BarItem {
            icon: "󰹑"
            tip: "Screenshot\nleft: region   right: whole monitor"
            onClicked: Commands.screenshotRegion()
            onRightClicked: Commands.screenshotMonitor()
        }
        BarItem {
            icon: Toggles.bluetooth.icon
            color: Toggles.bluetooth.on ? Theme.accent : Theme.fg
            tip: Toggles.bluetooth.tip
            onClicked: Toggles.toggle("bluetooth")
            onRightClicked: Commands.bluetooth()
        }
        BarItem {
            icon: Toggles.nightlight.icon
            color: Toggles.nightlight.on ? Theme.accent : Theme.fg
            tip: Toggles.nightlight.tip
            onClicked: Toggles.toggle("nightlight")
        }
        BarItem {
            readonly property string other: Theme.name === "light" ? "dark" : "light"
            icon: "󰔎"
            tip: "Switch to " + other
            onClicked: Theme.set(other)
        }
    }

    BarItem {
        icon: "󰒓"
        tip: "Quick settings"
        onClicked: root.togglePanel("quick")
    }
}
