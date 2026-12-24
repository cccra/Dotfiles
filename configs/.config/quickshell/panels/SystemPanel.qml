import QtQuick
import Quickshell
import qs.services
import qs.widgets

// CPU, memory and temperature gauges, a CPU graph, disks and the busiest processes.
Panel {
    id: panel
    edge: "right"
    panelWidth: 300

    Connections {
        target: panel
        function onShownChanged() { if (panel.shown) graph.requestPaint(); }
    }

    // ── Header ──
    PanelHeader {
        title: "󰍹  System"
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "up " + Sys.uptime
            color: Theme.dim
        }
        IconBtn {
            icon: "󰏌"                  // the whole app
            onClicked: {
                Panels.close();
                Panels.run(Status.scripts + "/float-term.sh 900 600 htop");
            }
        }
    }

    // ── Gauges ──
    Row {
        id: rings
        width: parent.width
        spacing: 20
        readonly property real cell: (width - 2 * spacing) / 3
        Ring {
            width: rings.cell
            thickness: 5
            height: Math.min(width, 104)
            value: Sys.cpu
            text: Math.round(Sys.cpu * 100) + "%"
            name: "CPU"
        }
        Ring {
            width: rings.cell
            thickness: 5
            height: Math.min(width, 104)
            value: Sys.memUsed / Sys.memTotal
            fill: value > 0.9 ? Theme.red : Theme.second
            text: Sys.memUsed.toFixed(1) + "G"
            name: "Memory"
            detail: "of " + Sys.memTotal.toFixed(1) + "G"
        }
        Ring {
            width: rings.cell
            thickness: 5
            height: Math.min(width, 104)
            value: (Sys.temp - 30) / 70  // 30 to 100 °C
            text: Math.round(Sys.temp) + "°"
            name: "Temp"
            detail: Sys.fan + " rpm"
            fill: Sys.temp > 85 ? Theme.red : Theme.accent
        }
    }

    // ── CPU over the last two minutes ──
    Rectangle {
        width: parent.width
        height: 74
        radius: Theme.radiusInner
        color: Theme.surface

        Txt {
            x: Theme.cardPad
            y: 8
            z: 1
            text: "load " + Sys.load
            font.pixelSize: 10
            color: Theme.dim
        }

        Canvas {
            id: graph
            anchors.fill: parent
            anchors.margins: 1
            anchors.bottomMargin: 6
            property var samples: Sys.cpuHistory
            readonly property color line: Theme.accent
            onSamplesChanged: if (panel.shown) requestPaint()
            onLineChanged: if (panel.shown) requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const n = Sys.historyLength, pts = samples;
                if (pts.length < 2) return;
                const step = width / (n - 1), x0 = width - (pts.length - 1) * step;
                const y = v => height - 2 - v * (height - 28);
                ctx.beginPath();
                ctx.moveTo(x0, height);
                for (let i = 0; i < pts.length; i++) ctx.lineTo(x0 + i * step, y(pts[i]));
                ctx.lineTo(width, height);
                ctx.closePath();
                const grad = ctx.createLinearGradient(0, 0, 0, height);
                grad.addColorStop(0, Qt.alpha(Theme.accent, 0.45));
                grad.addColorStop(1, Qt.alpha(Theme.accent, 0.02));
                ctx.fillStyle = grad;
                ctx.fill();
                ctx.beginPath();
                for (let i = 0; i < pts.length; i++) ctx.lineTo(x0 + i * step, y(pts[i]));
                ctx.strokeStyle = Theme.accent;
                ctx.lineWidth = 1.5;
                ctx.stroke();
            }
        }
    }

    Meter {
        visible: Sys.swapTotal > 0
        width: parent.width
        label: "󰾴  Swap"
        detail: Sys.swapUsed.toFixed(1) + " / " + Sys.swapTotal.toFixed(1) + " GiB"
        value: Sys.swapUsed / Sys.swapTotal
    }

    // ── Disks ──
    Repeater {
        model: Sys.disks
        Meter {
            required property var modelData
            width: parent.width
            label: "󰋊  " + modelData.mount
            detail: modelData.used + " / " + modelData.size
            value: modelData.pct
        }
    }

    // ── Processes ──
    Column {
        width: parent.width
        spacing: 3
        Item {
            width: parent.width
            height: 16
            Txt { anchors.left: parent.left; text: "Top processes"; color: Theme.dim; font.pixelSize: 10 }
            Txt { anchors.right: parent.right; text: "cpu    mem"; color: Theme.dim; font.pixelSize: 10 }
        }
        Repeater {
            model: Sys.procs
            Item {
                required property var modelData
                width: parent.width
                height: 16
                Txt { anchors.left: parent.left; width: parent.width - 100; text: modelData.name }
                Txt { anchors.right: parent.right; width: 100; horizontalAlignment: Text.AlignRight; text: modelData.cpu.padStart(5) + "  " + modelData.mem.padStart(5); color: Theme.accent }
            }
        }
    }
}
