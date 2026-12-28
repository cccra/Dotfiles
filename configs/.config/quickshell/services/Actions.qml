pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

// What the launcher offers besides apps: the panels, switches such as Bluetooth, programs
// that the shell opens, and ending the session. services/Apps.qml searches them with the apps.
//
// The launcher closes as one runs, so the details of a switch say what it will do.
Singleton {
    id: root

    readonly property var available: [..._panels, ..._switches, ..._modes, ..._programs,
                                      ..._links.instances, ..._reviews.instances,
                                      ..._folders.instances, ..._session.instances]
        .filter(action => action.available)

    // Another program can change the switches, so the launcher asks for a check as it opens.
    function check() {
        Toggles.check();
        Network.check();
    }

    // ── Panels ──
    component PanelAction: Action {
        required property string panel   // as in Panels
        key: "panel:" + panel
        detail: "Panel"
        leads: true
        onRun: Panels.toggleOn(panel, Panels.screen)
    }
    readonly property list<PanelAction> _panels: [
        PanelAction { panel: "calendar"; name: "Calendar"; icon: "󰃭"; words: "agenda events month" },
        PanelAction { panel: "tasks"; name: "Tasks"; icon: "󰄲"; words: "todo inbox next add" },
        PanelAction { panel: "media"; name: "Media"; icon: "󰝚"; words: "music player song" },
        PanelAction { panel: "system"; name: "System"; icon: "󰍛"; words: "cpu ram memory temperature fan disk stats monitor" },
        PanelAction { panel: "notifications"; name: "Notifications"; icon: "󰂚"; words: "history bell" },
        PanelAction { panel: "quick"; name: "Quick settings"; icon: "󰒓"; words: "volume microphone brightness battery" },
        PanelAction { panel: "displays"; name: "Displays"; icon: "󰍺"; words: "monitors screens resolution scale mirror settings" },
        PanelAction { panel: "wallpapers"; name: "Wallpapers"; icon: "󰸉"; words: "background picture" },
        PanelAction { panel: "tweaks"; name: "UI tweaks"; icon: "󰘮"; words: "gaps corners borders transparency opacity blur glass animations look settings" },
        PanelAction { panel: "keys"; name: "Keybindings"; icon: "󰌌"; words: "keyboard shortcuts help"; detail: "All of them" },
        PanelAction { panel: "power"; name: "Power menu"; icon: "󰐥"; words: "session"; detail: "Lock, sleep, exit, reboot or power off" }
    ]

    // ── Switches ──
    component SwitchAction: Action {
        property string more: ""
        detail: on ? "On  ·  turn off" : "Off  ·  turn on"
        // "bluetooth off" finds it only while there is something to turn off.
        words: "toggle switch turn " + (on ? "off disable " : "on enable ") + more
    }
    readonly property list<Action> _switches: [
        SwitchAction {
            key: "bluetooth"
            name: "Bluetooth"
            icon: on ? "󰂯" : "󰂲"
            on: Toggles.bluetooth.on
            onRun: Toggles.toggle("bluetooth")
        },
        SwitchAction {
            key: "nightlight"
            name: "Night light"
            icon: "󰖔"
            more: "warm hyprsunset"
            on: Toggles.nightlight.on
            onRun: Toggles.toggle("nightlight")
        },
        SwitchAction {
            key: "dnd"
            name: "Do not disturb"
            icon: on ? "󰂛" : "󰂚"
            more: "dnd notifications silence quiet"
            on: Notifs.dnd
            onRun: Osd.flipDnd()
        },
        SwitchAction {
            key: "mute"
            name: "Mute"
            icon: on ? "󰝟" : "󰕾"
            more: "unmute sound volume speakers audio"
            available: Audio.speaker !== null
            on: Audio.muted
            onRun: Audio.toggleMute()
        },
        SwitchAction {
            key: "mute-mic"
            name: "Mute microphone"
            icon: on ? "󰍭" : "󰍬"
            more: "unmute mic input"
            available: Audio.mic !== null
            on: Audio.micMuted
            onRun: Audio.toggleMicMute()
        },
        Action {
            readonly property string other: Theme.name === "light" ? "dark" : "light"
            key: "theme"
            name: "Light or dark"
            icon: "󰔎"
            detail: Utils.capitalized(Theme.name) + "  ·  switch to " + other
            words: "theme mode colours toggle switch"
            onRun: Theme.set(other)
        },
        Action {
            key: "bar"
            name: "Show or hide the bar"
            icon: "󰍜"
            detail: BarMode.hidden ? "Hidden  ·  show" : "Shown  ·  hide"
            words: "toggle"
            onRun: BarMode.hidden = !BarMode.hidden
        },
        Action {
            readonly property bool left: BarMode.name === "left"
            key: "bar-place"
            name: "Bar on top or left"
            icon: left ? "󱂪" : "󱔓"
            detail: left ? "Left  ·  move to the top" : "Top  ·  move to the left"
            words: "flip move position"
            onRun: Commands.flipBar()
        }
    ]

    // ── Power modes ──
    component ModeAction: Action {
        required property int profile
        detail: on ? "Power mode  ·  in use" : "Power mode"
        words: "power mode battery profile"
        available: PowerProfiles.hasPerformanceProfile
        on: PowerProfiles.profile === profile
        onRun: PowerProfiles.profile = profile
    }
    readonly property list<ModeAction> _modes: [
        ModeAction { key: "mode:saver"; name: "Saver"; icon: "󰌪"; profile: PowerProfile.PowerSaver },
        ModeAction { key: "mode:balanced"; name: "Balanced"; icon: "󰾅"; profile: PowerProfile.Balanced },
        ModeAction { key: "mode:fast"; name: "Fast"; icon: "󰓅"; profile: PowerProfile.Performance }
    ]

    // ── Programs ──
    readonly property list<Action> _programs: [
        Action {
            key: "screenshot-region"
            name: "Screenshot of a region"
            icon: "󰹑"
            words: "capture"
            onRun: Commands.screenshotRegion()
        },
        Action {
            key: "screenshot-screen"
            name: "Screenshot of the screen"
            icon: "󰹑"
            words: "capture monitor full"
            onRun: Commands.screenshotMonitor()
        },
        Action {
            key: "wifi"
            name: "Wi-Fi"
            icon: Network.ssid ? "󰤨" : "󰤭"
            detail: Network.ssid || "Not connected"
            words: "wifi network internet wireless impala"
            onRun: Commands.wifi()
        },
        Action {
            key: "bluetooth-devices"
            name: "Bluetooth devices"
            icon: "󰂱"
            detail: "bluetoothctl"
            words: "pair connect headphones"
            onRun: Commands.bluetooth()
        },
        Action {
            key: "mixer"
            name: "Audio mixer"
            icon: "󰕾"
            detail: "wiremix"
            words: "sound volume output input"
            onRun: Commands.mixer()
        },
        Action {
            key: "librivox"
            name: "Record for LibriVox"
            icon: "󰍬"
            detail: "Scrolling reader and recorder"
            words: "audiobook narrate narration read aloud book chapter microphone voice teleprompter"
            onRun: Commands.librivox()
        },
        Action {
            key: "review-end"
            group: "spec"
            name: "End the review"
            icon: "󰈉"
            detail: "Notifications and the bar come back"
            words: "stop finish client"
            available: Review.on
            onRun: Review.stop()
        },
        Action {
            key: "claude-waiting"
            group: "claude"
            name: "Claude sessions waiting for you"
            icon: "󰚩"
            detail: "In the Claude app"
            words: "needs input answer reply agents code"
            onRun: Claude.waiting()
        },
        // What keeps the specification from being searched, in place of its pages.
        Action {
            key: "specs-problem"
            group: "spec"
            name: "Search in " + (Specs.name || "documents")
            icon: "󰀦"
            detail: Specs.problem
            words: "documentation docs pdf pages specification setup"
            available: Specs.problem !== ""
            onRun: Specs.published ? Specs.update(false) : Commands.link("https://github.com/cccra/Dotfiles#specification")
        },
        Action {
            key: "specs-update"
            group: "spec"
            name: "Latest edition of " + Specs.name
            icon: "󰚰"
            detail: Specs.updating ? "Checking" : Specs.error || (Specs.edition ? Specs.edition + " is here" : "None here yet")
            words: "update check download spec pdf"
            available: Specs.published
            onRun: Specs.update(false)
        }
    ]

    // ── What goes with the specification ──
    // A link whose app is installed is in the launcher as that app.
    Variants {
        id: _links
        model: Specs.links.filter(link => !Commands.appOf(link))
        Action {
            required property var modelData
            key: "link:" + modelData.name
            group: "spec"
            name: modelData.name
            icon: "󰌹"
            detail: modelData.daily ? "In a window of its own" : "Link"
            words: Specs.name + " " + (modelData.words || "")
            onRun: modelData.daily ? Daily.open() : Commands.link(modelData.url)
        }
    }
    // A review of one of the links, or the end of it.
    Variants {
        id: _reviews
        model: Review.on ? [] : Specs.links.filter(link => link.review)
        Action {
            required property var modelData
            key: "review:" + modelData.name
            group: "spec"
            name: "Review " + modelData.name
            icon: "󰈈"
            detail: "Full screen, without notifications or the bar"
            words: Specs.name + " present show client start " + (modelData.words || "")
            onRun: Review.start(modelData.url)
        }
    }
    Variants {
        id: _folders
        model: Specs.folders
        Action {
            required property var modelData
            key: "folder:" + modelData.name
            group: "spec"
            name: modelData.name
            icon: "󰉋"
            detail: "Terminal in " + modelData.path.replace(Utils.home, "~")
            words: Specs.name + " folder terminal " + (modelData.words || "")
            onRun: Commands.terminalIn(modelData.path)
        }
    }

    // ── The session, as in the power menu ──
    Variants {
        id: _session
        model: Commands.session
        Action {
            required property var modelData
            key: "session:" + modelData.label
            name: modelData.label
            icon: modelData.icon
            words: "session " + modelData.words
            confirm: modelData.confirm
            onRun: Commands.run(modelData.command)
        }
    }
}
