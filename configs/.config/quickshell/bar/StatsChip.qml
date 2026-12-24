import QtQuick
import qs.services

// How busy the computer is: the processor, and the rest under the pointer.
BarChip {
    id: root

    pending: more.pending
    out: more.out
    most: more.most

    // The sensors are read only while they show. The system panel sees to it by itself.
    Timer {
        running: more.open && !SystemStats.panelOpen
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: SystemStats.readSensors()
    }

    Reveal {
        id: more
        open: root.hovered || root.bar.openPanel === "system"

        BarItem {
            readonly property var disk: SystemStats.rootDisk
            visible: !root.bar.tight
            icon: "󰋊"
            label: disk ? Math.round(disk.part * 100) + "%" : ""
            tip: disk ? disk.used + " used of " + disk.size + " on /" : ""
            onClicked: root.togglePanel("system")
        }
        BarItem {
            visible: !root.bar.tight
            icon: "󰈐"
            label: SystemStats.fan
            color: SystemStats.fan > 4500 ? Theme.red : Theme.fg
            tip: "Fan: " + SystemStats.fan + " RPM"
            onClicked: root.togglePanel("system")
        }
        BarItem {
            icon: "󰔏"
            label: Math.round(SystemStats.temperature) + "°"
            color: SystemStats.temperature > 85 ? Theme.red : Theme.fg
            tip: "CPU temperature: " + Math.round(SystemStats.temperature) + " °C"
            onClicked: root.togglePanel("system")
        }
        BarItem {
            icon: "󰘚"
            label: SystemStats.memoryUsed.toFixed(1) + "G"
            tip: "RAM " + SystemStats.memoryUsed.toFixed(1) + "G / " + SystemStats.memoryTotal.toFixed(1) + "G\n"
                 + "Swap " + SystemStats.swapUsed.toFixed(1) + "G / " + SystemStats.swapTotal.toFixed(1) + "G"
            onClicked: root.togglePanel("system")
        }
    }

    BarItem {
        id: processor
        readonly property int percent: Math.round(SystemStats.cpu * 100)
        icon: "󰍛"
        label: root.bar.tight ? percent : BarMode.vertical ? percent + "%" : String(percent).padStart(2) + "%"
        bold: true
        tip: "CPU " + percent + "%"
        onClicked: root.togglePanel("system")

        // A small bar for each core.
        Row {
            visible: !root.bar.tight
            height: 10
            spacing: 1
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    anchors.bottom: parent.bottom
                    width: 4
                    height: Math.max(1, Math.round(10 * (SystemStats.cores[index] || 0)))
                    color: processor.ink
                }
            }
        }
    }
}
