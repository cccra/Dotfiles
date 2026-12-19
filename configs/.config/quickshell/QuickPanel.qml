import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Quick settings: volume, mic and brightness sliders, toggle tiles, battery.
// Tiles: left click toggles, right click opens the full tool.
Popup {
    id: panel
    name: "quick"
    edge: "right"
    panelWidth: 340

    readonly property string scripts: Quickshell.env("HOME") + "/.config/waybar/scripts"
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [panel.sink, panel.source]
    }

    // ── Toggle state, read from the script Waybar uses ──
    property var toggles: ({})
    property string ssid: ""

    Process {
        id: stateProc
        command: ["sh", "-c",
            "for t in nightlight dnd bluetooth; do printf '%s=' $t; " + panel.scripts + "/toggle.sh $t state; done; " +
            "printf 'ssid='; iwctl station wlan0 show 2>/dev/null | sed -n 's/^ *Connected network *//p' | sed 's/ *$//'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = {};
                for (const line of text.trim().split("\n")) {
                    const i = line.indexOf("=");
                    if (i > 0) s[line.slice(0, i)] = line.slice(i + 1);
                }
                panel.ssid = s.ssid || "";
                panel.toggles = s;
            }
        }
    }
    function refresh() { if (!stateProc.running) stateProc.running = true; }
    onShownChanged: if (shown) refresh()

    Process {
        id: toggleProc
        property string name: ""
        command: ["sh", "-c", panel.scripts + "/toggle.sh " + name + " toggle"]
        onExited: panel.refresh()
    }
    function toggle(name: string) {
        if (toggleProc.running) return;
        // Optimistic flip so the tile responds immediately.
        const s = Object.assign({}, toggles);
        s[name] = s[name] === "on" ? "off" : "on";
        toggles = s;
        toggleProc.name = name;
        toggleProc.running = true;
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
        spacing: 8
        readonly property real tileWidth: (width - spacing) / 2

        Tile {
            width: parent.tileWidth
            icon: panel.ssid ? "󰤨" : "󰤭"
            label: "Wi-Fi"
            sub: panel.ssid || "Not connected"
            on: panel.ssid !== ""
            onClicked: panel.launch("$HOME/.config/waybar/scripts/float-term.sh 400 500 impala")
            onRightClicked: panel.launch("$HOME/.config/waybar/scripts/float-term.sh 400 500 impala")
        }
        Tile {
            width: parent.tileWidth
            icon: panel.toggles.bluetooth === "on" ? "󰂯" : "󰂲"
            label: "Bluetooth"
            sub: panel.toggles.bluetooth === "on" ? "On" : "Off"
            on: panel.toggles.bluetooth === "on"
            onClicked: panel.toggle("bluetooth")
            onRightClicked: panel.launch("$HOME/.config/waybar/scripts/float-term.sh 600 400 bluetoothctl")
        }
        Tile {
            width: parent.tileWidth
            icon: "󰖔"
            label: "Night light"
            sub: panel.toggles.nightlight === "on" ? "Scheduled" : "Off"
            on: panel.toggles.nightlight === "on"
            onClicked: panel.toggle("nightlight")
        }
        Tile {
            width: parent.tileWidth
            icon: panel.toggles.dnd === "on" ? "󰂛" : "󰂚"
            label: "Do not disturb"
            sub: panel.toggles.dnd === "on" ? "Notifications held" : "Off"
            on: panel.toggles.dnd === "on"
            onClicked: panel.toggle("dnd")
            onRightClicked: Panels.run("dunstctl history-pop")
        }
        Tile {
            width: parent.tileWidth
            icon: "󰕾"
            label: "Mixer"
            sub: "wiremix"
            onClicked: panel.launch("$HOME/.config/waybar/scripts/float-term.sh 600 400 wiremix")
        }
        Tile {
            width: parent.tileWidth
            icon: "󰹑"
            label: "Screenshot"
            sub: "Region · right: screen"
            onClicked: panel.launch("sleep 0.3; " + panel.scripts + "/screenshot.sh")
            onRightClicked: panel.launch("sleep 0.3; " + panel.scripts + "/screenshot.sh full")
        }
    }

    // ── Battery ──
    Rectangle {
        width: parent.width
        height: 64
        radius: 8
        color: Theme.surface

        Txt {
            id: batPct
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: Sys.batPct + "%"
            font.pixelSize: 24
            font.bold: true
            color: Sys.batStatus === "Charging" ? Theme.green : (Sys.batPct <= 15 ? Theme.red : Theme.fg)
        }
        Column {
            anchors.left: batPct.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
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
    }
}
