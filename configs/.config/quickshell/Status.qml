pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// State that comes from scripts and polling: the next event, the network, the
// night light and Bluetooth toggles, and whether headphones are plugged in.
// Quick settings uses the toggles; everything polls only for Quickshell's bar.
Singleton {
    id: root

    readonly property string scripts: Quickshell.env("HOME") + "/.config/waybar/scripts"

    // ── Next event ──
    property string event: ""            // "14:00 Title", empty when nothing is close
    property string eventTip: ""

    function refreshAgenda() { if (Mode.bar && !agendaProc.running) agendaProc.running = true; }
    Process {
        id: agendaProc
        command: [root.scripts + "/agenda.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                const o = root.parse(text);
                root.event = root.plain(o.text).replace(/^\S+ /, "");     // drop the icon
                root.eventTip = root.plain(o.tooltip);
            }
        }
    }

    // The scripts print Waybar JSON with Pango markup.
    function parse(json) {
        try { return JSON.parse(json); } catch (e) { return {}; }
    }
    function plain(s) {
        return (s || "").replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]*>/g, "")
                        .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"')
                        .replace(/&(apos|#39);/g, "'").replace(/&amp;/g, "&").trim();
    }

    // ── Toggles ──
    // name -> {on, icon, tip}
    property var toggles: ({})
    property string ssid: ""

    function isOn(name: string): bool { return toggles[name] ? toggles[name].on : false; }
    function refresh() {
        if (!stateProc.running) stateProc.running = true;
        if (!ssidProc.running) ssidProc.running = true;
    }
    Process {
        id: ssidProc
        command: ["sh", "-c", "timeout 5 iwctl station wlan0 show 2>/dev/null | sed -n 's/^ *Connected network *//p' | sed 's/ *$//'"]
        stdout: StdioCollector { onStreamFinished: root.ssid = text.trim() }
    }
    Process {
        id: stateProc
        command: ["sh", "-c",
            "for t in nightlight bluetooth; do printf '%s=' $t; timeout 5 " + root.scripts + "/toggle.sh $t || echo; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = {};
                for (const line of text.trim().split("\n")) {
                    const i = line.indexOf("="), name = line.slice(0, i), value = line.slice(i + 1);
                    if (i > 0) {
                        const o = root.parse(value);
                        t[name] = { on: o.class !== "off", icon: o.text || "", tip: o.tooltip || "" };
                    }
                }
                root.toggles = t;
            }
        }
    }
    Process {
        id: toggleProc
        onExited: root.refresh()
    }
    function toggle(name: string) {
        if (toggleProc.running) return;
        // Flip it straight away; the refresh confirms it.
        const t = Object.assign({}, toggles);
        t[name] = Object.assign({ icon: "", tip: "" }, t[name], { on: !isOn(name) });
        toggles = t;
        toggleProc.command = [scripts + "/toggle.sh", name, "toggle"];
        toggleProc.running = true;
    }

    Timer {
        running: Mode.bar
        interval: 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshAgenda()
    }
    Timer {
        running: Mode.bar
        interval: 30000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    // ── Network ──
    property bool wired: false
    property int signal: 0               // Wi-Fi link quality in %, 0 when disconnected
    onSignalChanged: if ((signal > 0) !== (ssid !== "")) refresh()

    FileView {
        id: wiredFile
        path: "/sys/class/net/enp0s31f6/operstate"
        printErrors: false
        onLoaded: root.wired = text().trim() === "up"
    }
    FileView {
        id: wifiFile
        path: "/proc/net/wireless"
        printErrors: false
        onLoaded: {
            const m = text().match(/^\s*wlan0:\s+\S+\s+(\d+)/m);
            root.signal = m ? Math.min(100, Math.round(Number(m[1]) / 70 * 100)) : 0;
        }
    }
    Timer {
        running: Mode.bar
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: { wiredFile.reload(); wifiFile.reload(); }
    }

    // ── Headphones ──
    property bool headphones: false
    Process {
        running: Mode.bar
        command: ["pactl", "subscribe"]
        environment: ({ LC_ALL: "C" })
        stdout: SplitParser {
            onRead: line => { if (/on (card|server) /.test(line)) portTimer.restart(); }
        }
        onRunningChanged: if (!running && Mode.bar) resubscribe.start()
        id: subscribeProc
    }
    Timer {
        id: resubscribe
        interval: 5000
        onTriggered: subscribeProc.running = Qt.binding(() => Mode.bar)
    }
    Timer {
        id: portTimer
        interval: 200
        running: Mode.bar
        onTriggered: portProc.running = true
    }
    Process {
        id: portProc
        command: ["sh", "-c", "LC_ALL=C pactl -f json list sinks | jq -r --arg d \"$(pactl get-default-sink)\" '.[] | select(.name == $d) | .active_port'"]
        stdout: StdioCollector {
            onStreamFinished: root.headphones = /headphone|headset/i.test(text)
        }
    }
}
