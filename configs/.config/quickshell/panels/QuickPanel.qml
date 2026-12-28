import QtQuick
import Quickshell
import qs.services
import qs.widgets

// Quick settings: levels, switches, light or dark, and the battery. A click on a tile
// switches it, and a right click opens the program for it.
Panel {
    id: root

    // Another program can change these too, so look every few seconds while it is open.
    Timer {
        running: root.shown
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            Toggles.check();
            Network.check();
        }
    }

    // Close the panel, then run one of the functions of Commands.
    function launch(command: var) {
        Panels.close();
        command();
    }

    panelWidth: 340

    // ── Levels ──
    Slider {
        id: volume
        width: parent.width
        icon: Audio.muted || !Audio.speaker ? "󰝟" : "󰕾"
        iconActs: true
        muted: Audio.muted
        value: Audio.volume
        onMoved: value => Audio.setVolume(value)
        onIconClicked: Audio.toggleMute()
    }
    Slider {
        width: parent.width
        icon: Audio.micMuted || !Audio.mic ? "󰍭" : "󰍬"
        iconActs: true
        muted: Audio.micMuted
        value: Audio.micVolume
        onMoved: value => Audio.setMicVolume(value)
        onIconClicked: Audio.toggleMicMute()
    }
    Slider {
        id: brightness
        width: parent.width
        icon: "󰃠"
        value: Brightness.value
        onMoved: value => Brightness.set(value)
    }
    // A key was pressed at the end of the range.
    Connections {
        target: Audio
        function onPushed(direction: int, held: bool) { volume.push(direction, held); }
    }
    Connections {
        target: Brightness
        function onPushed(direction: int, held: bool) { brightness.push(direction, held); }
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
            onClicked: root.launch(Commands.wifi)
            onRightClicked: root.launch(Commands.wifi)
        }
        Tile {
            width: parent.tileWidth
            icon: Toggles.bluetooth.on ? "󰂯" : "󰂲"
            label: "Bluetooth"
            detail: Toggles.bluetooth.on ? "On" : "Off"
            on: Toggles.bluetooth.on
            onClicked: Toggles.toggle("bluetooth")
            onRightClicked: root.launch(Commands.bluetooth)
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
            onClicked: root.launch(Commands.mixer)
        }
        Tile {
            width: parent.tileWidth
            icon: "󰹑"
            label: "Screenshot"
            detail: "Region · right: screen"
            onClicked: root.launch(Commands.screenshotRegion)
            onRightClicked: root.launch(Commands.screenshotMonitor)
        }
        Tile {
            width: parent.tileWidth
            icon: "󰍺"
            label: "Displays"
            detail: Quickshell.screens.length === 1 ? "1 in use" : Quickshell.screens.length + " in use"
            onClicked: Panels.toggleOn("displays", root.screen)
        }
        Tile {
            width: parent.tileWidth
            icon: "󰸉"
            label: "Wallpaper"
            detail: "Light and dark"
            onClicked: Panels.toggleOn("wallpapers", root.screen)
        }
        Tile {
            id: tweaks
            width: parent.tileWidth
            icon: "󰘮"
            label: "UI tweaks"
            detail: "Gaps, blur, more"
            onClicked: Panels.toggleOn("tweaks", root.screen)
        }
        ThemeSwitch {
            width: parent.tileWidth
            height: tweaks.height
        }
    }

    BatteryCard { width: parent.width }
}
