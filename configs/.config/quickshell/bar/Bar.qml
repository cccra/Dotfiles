import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import qs.services

// The always-visible strip: clock, next event and media at the start,
// workspaces in the middle, readings and controls at the end. Clicking an item
// opens its panel, which grows out of the item's chip.
Item {
    id: bar

    required property ShellScreen screen
    property var grown: []               // chips whose background a drawer draws
    property real pointer: -1            // where the pointer is along the bar, -1 while it is elsewhere
    property string openPanel: ""        // the panel open on this monitor
    property Item opener: null           // the chip clicked to open it
    // What is not in use dims while there are windows below; over an empty workspace all is lit.
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property bool dims: monitor !== null && monitor.activeWorkspace !== null
        && monitor.activeWorkspace.toplevels.values.length > 0

    property alias workspaces: workspaces
    property alias bell: bell
    readonly property BarSlider slider: brightness.held || brightness.open && !volume.open ? brightness : volume.open ? volume : null

    // Two chips can open the same panel: with it open from one, a click on the
    // other moves it there.
    function panel(name: string, chip: Item) {
        const move = openPanel === name && chipFor(name, opener) !== chip;
        opener = chip;
        if (move) return;
        Panels.toggleOn(name, screen);
    }
    // The chip a panel grows from: the one clicked, else the panel's usual one.
    function chipFor(name: string, clicked: Item): Item {
        const usual = { calendar: [clock], tasks: [tasks], media: [media, clock], system: [stats], quick: [levels], notifications: [bell] }[name] || [];
        const also = { calendar: [agenda], quick: [toggles] }[name] || [];
        if (clicked && clicked.visible && (usual.includes(clicked) || also.includes(clicked))) return clicked;
        return usual.find(c => c.visible) || null;
    }

    // ── Start ──
    BarStrip {
        id: startStrip
        x: BarMode.vertical ? Theme.barGap : Gaps.start + Theme.borderWidth
        y: BarMode.vertical ? Gaps.start + Theme.borderWidth : Theme.barGap
        spacing: 4

        BarChip {
            id: clock
            SystemClock {
                id: time
                precision: SystemClock.Minutes
            }
            BarItem {
                bold: true
                label: Qt.formatDateTime(time.date, BarMode.vertical ? "HH\nmm\n\nddd\ndd" : "HH:mm  ddd dd")
                onClicked: bar.panel("calendar", clock)
            }
        }

        BarChip {
            id: agenda
            visible: Calendar.nextEvent !== ""
            BarItem {
                icon: "󰃭"
                label: BarMode.vertical ? Calendar.nextEvent.split(" ")[0].replace(":", "\n") : Calendar.nextEvent
                color: Theme.accent
                tip: Calendar.nextEventTip
                onClicked: bar.panel("calendar", agenda)
                onRightClicked: Calendar.sync()
            }
        }

        BarChip {
            id: tasks
            readonly property int pressing: Tasks.pressing.length
            alert: pressing > 0
            BarItem {
                icon: "󰄲"
                label: tasks.pressing || ""
                color: tasks.pressing ? Theme.accent : Theme.fg
                tip: tasks.pressing ? "Due:\n" + Tasks.pressing.slice(0, 8).map(t => t.title).join("\n") : "Tasks"
                onClicked: bar.panel("tasks", tasks)
            }
        }

        BarChip {
            id: media
            readonly property MprisPlayer player: Media.current
            readonly property bool playing: player !== null && player.isPlaying
            function cut(s, n) { return s.length > n ? s.slice(0, n - 1) + "…" : s; }

            readonly property int shortest: 40       // the title, however little room there is
            readonly property int around: 28         // the glyph and the padding beside it
            readonly property int least: shortest + around

            visible: player !== null
            BarItem {
                icon: media.playing ? "󰎈" : "󰏤"
                label: BarMode.vertical || !media.player ? ""
                     : [media.cut(media.player.trackArtist, 20), media.cut(media.player.trackTitle, 32)].filter(s => s).join(" - ")
                // Leave room for the workspaces.
                maxLabel: Math.max(media.shortest, workspaces.start - middle.apart - startStrip.x - media.x - media.around)
                // Grey while paused, but not on top of being dimmed.
                color: media.playing || !media.lit ? Theme.fg : Theme.dim
                tip: media.player ? media.player.identity + "\n" + media.player.trackArtist + " - " + media.player.trackTitle : ""
                onClicked: bar.panel("media", media)
                onRightClicked: media.player.togglePlaying()
                onScrolled: step => step > 0 ? media.player.next() : media.player.previous()
            }
        }
    }

    // ── Middle: centred, and moved along when the start or the end needs the room.
    // A gap wider than the one between chips sets it apart from both. ──
    BarStrip {
        id: middle
        readonly property int apart: 12
        readonly property real centre: Math.round((BarMode.vertical ? bar.height - height : bar.width - width) / 2)
        // As far as it can go each way. Across the top the media title is cut to fit,
        // so only the least it can take counts.
        readonly property real first: apart + (BarMode.vertical ? startStrip.y + startStrip.height
            : startStrip.x + (media.visible ? media.x + media.least : startStrip.width))
        readonly property real end: (BarMode.vertical ? endStrip.y : endStrip.x) - apart
        readonly property real last: end - (BarMode.vertical ? height : width)
        function within(at: real): real { return Math.max(first, Math.min(last, at)); }
        // How far it has to move for both to fit.
        readonly property real shift: centre - within(centre)
        // It makes way as fast as they grow, and glides back behind them. They are
        // themselves moving, and a Behavior would start over at each step of it.
        property real eased: 0
        FrameAnimation {
            running: Math.abs(middle.shift - middle.eased) > 0.1
            onTriggered: middle.eased += (middle.shift - middle.eased) * (1 - Math.exp(-frameTime / 0.08))
        }
        readonly property real along: Math.round(within(centre - eased))
        x: BarMode.vertical ? Theme.barGap : along
        y: BarMode.vertical ? along : Theme.barGap
        Workspaces {
            id: workspaces
            monitor: bar.monitor
            room: middle.end - middle.first
            pending: stats.pending + toggles.pending + levels.pending
        }
    }

    // ── End: down the left there is less room, so levels show as icons, with the
    // numbers beside their sliders ──
    BarStrip {
        id: endStrip
        x: BarMode.vertical ? Theme.barGap : bar.width - width - Gaps.end - Theme.borderWidth
        y: BarMode.vertical ? bar.height - height - Gaps.end - Theme.borderWidth : Theme.barGap
        spacing: 4

        // Hover to see the rest.
        BarChip {
            id: stats
            pending: readings.pending
            Timer {
                running: readings.open && !SystemStats.panelOpen
                interval: 2000
                repeat: true
                triggeredOnStart: true
                onTriggered: SystemStats.readSensors()
            }
            Reveal {
                id: readings
                open: stats.hovered || bar.openPanel === "system"
                BarItem {
                    visible: !BarMode.vertical
                    icon: "󰋊"
                    label: SystemStats.rootDisk ? Math.round(SystemStats.rootDisk.part * 100) + "%" : ""
                    tip: SystemStats.rootDisk ? SystemStats.rootDisk.used + " used of " + SystemStats.rootDisk.size + " on /" : ""
                    onClicked: bar.panel("system", stats)
                }
                BarItem {
                    visible: !BarMode.vertical
                    icon: "󰈐"
                    label: SystemStats.fan
                    color: SystemStats.fan > 4500 ? Theme.red : Theme.fg
                    tip: "Fan: " + SystemStats.fan + " RPM"
                    onClicked: bar.panel("system", stats)
                }
                BarItem {
                    icon: "󰔏"
                    label: Math.round(SystemStats.temperature) + "°"
                    tip: "CPU temperature: " + Math.round(SystemStats.temperature) + " °C"
                    color: SystemStats.temperature > 85 ? Theme.red : Theme.fg
                    onClicked: bar.panel("system", stats)
                }
                BarItem {
                    icon: "󰘚"
                    label: SystemStats.memoryUsed.toFixed(1) + "G"
                    tip: "RAM " + SystemStats.memoryUsed.toFixed(1) + "G / " + SystemStats.memoryTotal.toFixed(1) + "G\nSwap "
                         + SystemStats.swapUsed.toFixed(1) + "G / " + SystemStats.swapTotal.toFixed(1) + "G"
                    onClicked: bar.panel("system", stats)
                }
            }
            BarItem {
                id: cpu
                icon: "󰍛"
                bold: true
                label: BarMode.vertical ? Math.round(SystemStats.cpu * 100) : String(Math.round(SystemStats.cpu * 100)).padStart(2) + "%"
                tip: "CPU " + Math.round(SystemStats.cpu * 100) + "%"
                onClicked: bar.panel("system", stats)
                Row {                    // a bar for each core
                    visible: !BarMode.vertical
                    spacing: 1
                    height: 10
                    Repeater {
                        model: 4
                        Rectangle {
                            required property int index
                            anchors.bottom: parent.bottom
                            width: 4
                            height: Math.max(1, Math.round(10 * (SystemStats.cores[index] || 0)))
                            color: cpu.ink
                        }
                    }
                }
            }
        }

        BarChip {
            id: toggles
            pending: switches.pending
            Timer {
                running: switches.open
                interval: 5000
                repeat: true
                triggeredOnStart: true
                onTriggered: Toggles.check()
            }
            Reveal {
                id: switches
                open: toggles.hovered
                BarItem {
                    icon: "󰹑"
                    tip: "Screenshot\nleft: region   right: whole monitor"
                    onClicked: Commands.screenshotRegion()
                    onRightClicked: Commands.screenshotMonitor()
                }
                BarItem {
                    readonly property var state: Toggles.bluetooth
                    icon: state.icon || "󰂲"
                    color: Toggles.bluetooth.on ? Theme.accent : Theme.fg
                    tip: state.tip
                    onClicked: Toggles.toggle("bluetooth")
                    onRightClicked: Commands.bluetooth()
                }
                BarItem {
                    readonly property var state: Toggles.nightlight
                    icon: state.icon || "󰖙"
                    color: Toggles.nightlight.on ? Theme.accent : Theme.fg
                    tip: state.tip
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
                onClicked: bar.panel("quick", toggles)
            }
        }

        BarChip {
            id: levels
            // The pointer on a slider is not on the bar.
            alert: brightness.open || volume.open || Battery.critical || Network.offline
            pending: brightness.pending + volume.pending
            BarItem {
                id: network
                icon: Network.wired ? "󰈀" : Network.offline ? "󰤭" : Utils.iconFor(Network.strength / 100, ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"])
                color: Network.offline ? Theme.red : Theme.fg
                tip: Network.wired ? "Wired" : Network.offline ? "Disconnected" : Network.ssid + " (" + Network.strength + "%)"
                onClicked: bar.panel("quick", levels)
                onRightClicked: Commands.wifi()
                onHoveredChanged: if (hovered) Network.check()
            }
            BarSlider {
                id: brightness
                kind: "brightness"
                icon: Utils.iconFor(Brightness.value, ["󰃞", "󰃟", "󰃝", "󰃠"])
                value: Brightness.value
                blocked: bar.openPanel === "quick"
                onMoved: v => Brightness.set(v)
                onClicked: bar.panel("quick", levels)
                onScrolled: step => Brightness.step(step)
            }
            BarSlider {
                id: volume
                kind: "volume"
                icon: Audio.muted ? "󰝟" : Audio.headphones ? "󰋋" : Utils.iconFor(Audio.volume, ["󰕿", "󰖀", "󰕾"])
                value: Audio.volume
                muted: Audio.muted
                blocked: bar.openPanel === "quick"
                onMoved: v => Audio.setVolume(v)
                color: Audio.muted ? Theme.red : Theme.fg
                onClicked: bar.panel("quick", levels)
                onMiddleClicked: Audio.toggleMute()
                onRightClicked: Commands.mixer()
                onScrolled: step => Audio.changeVolume(step * 0.02)
            }
            BarItem {
                id: battery
                icon: Battery.icon
                label: Battery.percent + (BarMode.vertical ? "" : "%")
                color: Battery.charging || Battery.pluggedIn ? Theme.green
                     : Battery.critical ? Theme.red
                     : Battery.percent <= 30 ? Theme.accent : Theme.fg
                tip: (Battery.timeLeft ? Battery.timeLeft + "\n" : "") + Battery.watts.toFixed(1) + " W"
                onClicked: bar.panel("quick", levels)
                // It blinks without fading, which would draw the bar at every frame.
                property bool faded: false
                opacity: Battery.critical && faded ? 0.35 : 1
                Timer {
                    running: Battery.critical
                    interval: 1000
                    repeat: true
                    onTriggered: battery.faded = !battery.faded
                }
            }
        }

        BarChip {
            id: bell
            alert: Notifs.unseen > 0 && !Notifs.dnd
            BarItem {
                icon: Notifs.dnd ? "󰂛" : Notifs.unseen ? "󰂚" : "󰂜"
                label: Notifs.unseen || ""
                color: Notifs.dnd ? Theme.dim : Notifs.unseen ? Theme.accent : Theme.fg
                tip: (Notifs.dnd ? "Do not disturb" : "Notifications") + "\nleft: history   right: do not disturb"
                onClicked: bar.panel("notifications", bell)
                onRightClicked: Notifs.toggleDnd()
            }
        }

        BarChip {
            BarItem {
                icon: "⏻"
                color: Theme.red
                tip: "Power menu"
                onClicked: Panels.toggleOn("power", bar.screen)
            }
        }
    }
}
