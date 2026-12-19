import QtQuick
import Quickshell

// CPU graph, memory, sensors, disks and the busiest processes.
Popup {
    id: panel
    name: "system"
    edge: "right"
    panelWidth: 340

    Connections {
        target: panel
        function onShownChanged() { if (panel.shown) graph.requestPaint(); }
    }

    // ── Header ──
    Item {
        width: parent.width
        height: 18
        Txt { anchors.left: parent.left; text: "󰍹  System"; font.bold: true }
        Txt { anchors.right: parent.right; text: "up " + Sys.uptime; color: Theme.dim }
    }

    // ── CPU ──
    Rectangle {
        width: parent.width
        height: 110
        radius: 8
        color: Theme.surface

        Column {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 10
            z: 1
            Txt { text: Math.round(Sys.cpu * 100) + "%"; font.pixelSize: 24; font.bold: true }
            Txt { text: "CPU  ·  load " + Sys.load; font.pixelSize: 10; color: Theme.dim }
        }
        Column {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            z: 1
            Txt {
                anchors.right: parent.right
                text: " " + Math.round(Sys.temp) + "°C"
                color: Sys.temp > 85 ? Theme.red : Theme.fg
            }
            Txt {
                anchors.right: parent.right
                text: "󰈐 " + Sys.fan + " rpm"
                font.pixelSize: 10
                color: Theme.dim
            }
        }

        Canvas {
            id: graph
            anchors.fill: parent
            anchors.margins: 1
            property var samples: Sys.cpuHistory
            onSamplesChanged: if (panel.shown) requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const n = Sys.historyLength, pts = samples;
                if (pts.length < 2) return;
                const step = width / (n - 1), x0 = width - (pts.length - 1) * step;
                const y = v => height - 4 - v * (height - 40);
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

    // ── Memory ──
    Meter {
        width: parent.width
        label: "󰘚  Memory"
        detail: Sys.memUsed.toFixed(1) + " / " + Sys.memTotal.toFixed(1) + " GiB"
        value: Sys.memUsed / Sys.memTotal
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

    IconBtn {
        anchors.right: parent.right
        icon: "󰄨"
        onClicked: {
            Panels.close();
            Panels.run("$HOME/.config/waybar/scripts/float-term.sh 900 600 htop");
        }
    }
}
