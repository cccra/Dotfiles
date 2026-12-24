import QtQuick
import qs.services
import qs.widgets

// How busy the computer is: the processor, memory and temperature, the disks and the
// busiest processes. services/SystemStats.qml reads them.
Panel {
    id: root

    panelWidth: 300

    PanelHeader {
        title: "󰍹  System"
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "up " + SystemStats.uptime
            color: Theme.dim
        }
        IconBtn {
            icon: "󰏌"                    // the whole app
            onClicked: {
                Panels.close();
                Commands.processes();
            }
        }
    }

    // ── Gauges ──
    component Gauge: Ring {
        width: (parent.width - 2 * parent.spacing) / 3
        height: Math.min(width, 104)
        thickness: 5
    }
    Row {
        width: parent.width
        spacing: 20
        Gauge {
            name: "CPU"
            text: Math.round(SystemStats.cpu * 100) + "%"
            value: SystemStats.cpu
        }
        Gauge {
            name: "Memory"
            text: SystemStats.memoryUsed.toFixed(1) + "G"
            detail: "of " + SystemStats.memoryTotal.toFixed(1) + "G"
            value: SystemStats.memoryUsed / SystemStats.memoryTotal
            fill: value > 0.9 ? Theme.red : Theme.second
        }
        Gauge {
            name: "Temp"
            text: Math.round(SystemStats.temperature) + "°"
            detail: SystemStats.fan + " rpm"
            value: (SystemStats.temperature - 30) / 70       // from 30 to 100 °C
            fill: SystemStats.temperature > 85 ? Theme.red : Theme.accent
        }
    }

    CpuGraph {
        width: parent.width
        active: root.shown
    }

    // ── Swap and disks ──
    Meter {
        visible: SystemStats.swapTotal > 0
        width: parent.width
        label: "󰾴  Swap"
        detail: SystemStats.swapUsed.toFixed(1) + " / " + SystemStats.swapTotal.toFixed(1) + " GiB"
        value: SystemStats.swapUsed / SystemStats.swapTotal
    }
    Repeater {
        model: SystemStats.disks
        Meter {
            required property var modelData
            width: parent.width
            label: "󰋊  " + modelData.mount
            detail: modelData.used + " / " + modelData.size
            value: modelData.part
        }
    }

    // ── Processes ──
    // One line: something at its start, and something at its end.
    component Line: Item {
        id: line
        property alias start: start
        property alias end: end
        width: parent.width
        height: 16
        Txt {
            id: start
            anchors.left: parent.left
            width: parent.width - end.width
        }
        Txt {
            id: end
            anchors.right: parent.right
            width: 100
            horizontalAlignment: Text.AlignRight
        }
    }
    Column {
        width: parent.width
        spacing: 3
        Line {
            start.text: "Top processes"
            start.font.pixelSize: Theme.fontSmall
            start.color: Theme.dim
            end.text: "cpu    mem"
            end.font.pixelSize: Theme.fontSmall
            end.color: Theme.dim
        }
        Repeater {
            model: SystemStats.processes
            Line {
                required property var modelData
                start.text: modelData.name
                end.text: modelData.cpu.padStart(5) + "  " + modelData.memory.padStart(5)
                end.color: Theme.accent
            }
        }
    }
}
