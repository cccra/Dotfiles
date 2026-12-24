import QtQuick
import Quickshell
import qs.services
import qs.widgets

// Quick settings: volume, mic and brightness sliders, toggle tiles, light or dark theme,
// battery with the power mode.
// Tiles: left click toggles, right click opens the full tool.
Panel {
    id: panel
    edge: "right"
    panelWidth: 340

    Timer {
        running: panel.shown
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            Toggles.check();
            Network.check();
        }
    }

    // Close the panel, then open a program.
    function launch(open: var) {
        Panels.close();
        open();
    }

    // ── Sliders ──
    Slider {
        width: parent.width
        icon: Audio.muted || !Audio.speaker ? "󰝟" : "󰕾"
        muted: Audio.muted
        value: Audio.volume
        onMoved: v => Audio.setVolume(v)
        onIconClicked: Audio.toggleMute()
    }
    Slider {
        width: parent.width
        icon: Audio.micMuted || !Audio.mic ? "󰍭" : "󰍬"
        muted: Audio.micMuted
        value: Audio.micVolume
        onMoved: v => Audio.setMicVolume(v)
        onIconClicked: Audio.toggleMicMute()
    }
    Slider {
        width: parent.width
        icon: "󰃠"
        value: Brightness.value
        onMoved: v => Brightness.set(v)
    }

    // ── Tiles ──
    Grid {
        width: parent.width
        columns: 2
        spacing: Theme.gap
        readonly property real tileWidth: (width - spacing) / 2

        Tile {
            width: parent.tileWidth
            icon: Network.ssid ? "󰤨" : "󰤭"
            label: "Wi-Fi"
            detail: Network.ssid || "Not connected"
            on: Network.ssid !== ""
            onClicked: panel.launch(Commands.wifi)
            onRightClicked: panel.launch(Commands.wifi)
        }
        Tile {
            width: parent.tileWidth
            icon: Toggles.bluetooth.on ? "󰂯" : "󰂲"
            label: "Bluetooth"
            detail: Toggles.bluetooth.on ? "On" : "Off"
            on: Toggles.bluetooth.on
            onClicked: Toggles.toggle("bluetooth")
            onRightClicked: panel.launch(Commands.bluetooth)
        }
        Tile {
            width: parent.tileWidth
            icon: "󰖔"
            label: "Night light"
            detail: Toggles.nightlight.on ? "On" : "Off"
            on: Toggles.nightlight.on
            onClicked: Toggles.toggle("nightlight")
        }
        Tile {
            width: parent.tileWidth
            icon: Notifs.dnd ? "󰂛" : "󰂚"
            label: "Do not disturb"
            detail: Notifs.dnd ? "Notifications held" : "Off"
            on: Notifs.dnd
            onClicked: Notifs.toggleDnd()
            onRightClicked: Panels.toggle("notifications")
        }
        Tile {
            width: parent.tileWidth
            icon: "󰕾"
            label: "Mixer"
            detail: "wiremix"
            onClicked: panel.launch(Commands.mixer)
        }
        Tile {
            width: parent.tileWidth
            icon: "󰹑"
            label: "Screenshot"
            detail: "Region · right: screen"
            onClicked: panel.launch(Commands.screenshotRegion)
            onRightClicked: panel.launch(Commands.screenshotMonitor)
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
            text: Battery.percent + "%"
            font.pixelSize: 24
            font.bold: true
            color: Battery.charging ? Theme.green : Battery.critical ? Theme.red : Theme.fg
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
                text: [Battery.status, Battery.timeLeft].filter(part => part).join("  ·  ")
            }
            Txt {
                width: parent.width
                color: Theme.dim
                font.pixelSize: 10
                text: (Battery.watts > 0 ? Battery.watts.toFixed(1) + " W  ·  " : "")
                      + "health " + Math.round(Battery.health * 100) + "%  ·  " + Battery.cycles + " cycles"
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
