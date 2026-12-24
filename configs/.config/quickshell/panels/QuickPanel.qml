import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.services
import qs.widgets

// Quick settings: volume, mic and brightness sliders, toggle tiles, light or dark theme,
// battery with the power mode.
// Tiles: left click toggles, right click opens the full tool.
Panel {
    id: panel
    edge: "right"
    panelWidth: 340

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [panel.sink, panel.source]
    }

    Timer {
        running: panel.shown
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: Status.check()
    }

    function launch(cmd: string) {
        Panels.close();
        Panels.run(cmd);
    }

    // ── Sliders ──
    Slider {
        width: parent.width
        icon: !panel.sink || panel.sink.audio.muted ? "󰝟" : "󰕾"
        muted: panel.sink !== null && panel.sink.audio.muted
        value: panel.sink ? panel.sink.audio.volume : 0
        onMoved: v => { if (panel.sink) panel.sink.audio.volume = v; }
        onIconClicked: if (panel.sink) panel.sink.audio.muted = !panel.sink.audio.muted
    }
    Slider {
        width: parent.width
        icon: !panel.source || panel.source.audio.muted ? "󰍭" : "󰍬"
        muted: panel.source !== null && panel.source.audio.muted
        value: panel.source ? panel.source.audio.volume : 0
        onMoved: v => { if (panel.source) panel.source.audio.volume = v; }
        onIconClicked: if (panel.source) panel.source.audio.muted = !panel.source.audio.muted
    }
    Slider {
        width: parent.width
        icon: "󰃠"
        value: Sys.brightness
        onMoved: v => Sys.setBrightness(Math.max(0.01, v))
    }

    // ── Tiles ──
    Grid {
        width: parent.width
        columns: 2
        spacing: Theme.gap
        readonly property real tileWidth: (width - spacing) / 2

        Tile {
            width: parent.tileWidth
            icon: Status.ssid ? "󰤨" : "󰤭"
            label: "Wi-Fi"
            sub: Status.ssid || "Not connected"
            on: Status.ssid !== ""
            onClicked: panel.launch(Status.scripts + "/float-term.sh 400 500 impala")
            onRightClicked: panel.launch(Status.scripts + "/float-term.sh 400 500 impala")
        }
        Tile {
            width: parent.tileWidth
            icon: Status.isOn("bluetooth") ? "󰂯" : "󰂲"
            label: "Bluetooth"
            sub: Status.isOn("bluetooth") ? "On" : "Off"
            on: Status.isOn("bluetooth")
            onClicked: Status.toggle("bluetooth")
            onRightClicked: panel.launch(Status.scripts + "/float-term.sh 600 400 bluetoothctl")
        }
        Tile {
            width: parent.tileWidth
            icon: "󰖔"
            label: "Night light"
            sub: Status.isOn("nightlight") ? "On" : "Off"
            on: Status.isOn("nightlight")
            onClicked: Status.toggle("nightlight")
        }
        Tile {
            width: parent.tileWidth
            icon: Notifs.dnd ? "󰂛" : "󰂚"
            label: "Do not disturb"
            sub: Notifs.dnd ? "Notifications held" : "Off"
            on: Notifs.dnd
            onClicked: Notifs.toggleDnd()
            onRightClicked: Panels.toggle("notifications")
        }
        Tile {
            width: parent.tileWidth
            icon: "󰕾"
            label: "Mixer"
            sub: "wiremix"
            onClicked: panel.launch(Status.scripts + "/float-term.sh 600 400 wiremix")
        }
        Tile {
            width: parent.tileWidth
            icon: "󰹑"
            label: "Screenshot"
            sub: "Region · right: screen"
            onClicked: panel.launch("sleep 0.3; " + Status.scripts + "/screenshot.sh")
            onRightClicked: panel.launch("sleep 0.3; " + Status.scripts + "/screenshot.sh full")
        }
    }

    ThemeSwitch { width: parent.width }

    // ── Battery ──
    Rectangle {
        width: parent.width
        height: power.visible ? 64 + power.height + Theme.cardPad : 64
        radius: Theme.radiusInner
        color: Theme.surface

        Txt {
            id: batPct
            anchors.left: parent.left
            anchors.leftMargin: Theme.cardPad
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 32
            text: Sys.batPct + "%"
            font.pixelSize: 24
            font.bold: true
            color: Sys.batStatus === "Charging" ? Theme.green : (Sys.batPct <= 15 ? Theme.red : Theme.fg)
        }
        Column {
            anchors.left: batPct.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: Theme.cardPad
            anchors.verticalCenter: batPct.verticalCenter
            spacing: 2
            Txt {
                width: parent.width
                text: Sys.batStatus + (Sys.batTime ? "  ·  " + Sys.batTime + (Sys.batStatus === "Charging" ? " to full" : " left") : "")
            }
            Txt {
                width: parent.width
                color: Theme.dim
                font.pixelSize: 10
                text: (Sys.batWatts > 0 ? Sys.batWatts.toFixed(1) + " W  ·  " : "")
                      + "health " + Math.round(Sys.batHealth * 100) + "%  ·  " + Sys.batCycles + " cycles"
            }
        }
        PowerSwitch {
            id: power
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Theme.cardPad
            color: Theme.surfaceHi
        }
    }
}
