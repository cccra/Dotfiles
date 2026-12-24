pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// State that comes from scripts and polling: the next event, the network, the
// night light and Bluetooth toggles, and whether headphones are plugged in.
// The bar shows all of it; quick settings uses the toggles.
Singleton {
    id: root

    readonly property string scripts: Quickshell.shellPath("scripts")

    // ── Next event ──
    // The events of today and tomorrow, read again only when the calendars or the day
    // change. Which of them is next follows from the time.
    property var events: []              // [{ day, date, time, title }], day and date in ISO; time is "" for all day
    property string _agendaStamp: ""     // of the calendars as last read

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // "14:00 Title" of the next one within 12 hours, empty when nothing is close.
    readonly property string event: {
        const at = d => Qt.formatDateTime(d, "yyyy-MM-dd HH:mm");
        const now = at(clock.date), until = at(new Date(clock.date.getTime() + 12 * 3600000));
        const next = events.map(e => ({ at: e.date + " " + e.time, e: e })).find(n => n.e.time && n.at > now && n.at <= until);
        return next ? next.e.time + " " + [...next.e.title].slice(0, 28).join("") : "";
    }
    readonly property string eventTip: {
        const today = Qt.formatDate(clock.date, "yyyy-MM-dd");
        return events.map((e, i) => (i && events[i - 1].day === e.day ? "" : (e.day === today ? "Today" : "Tomorrow") + "\n")
                                    + [e.time, e.title].filter(s => s).join(" ")).join("\n");
    }

    function refreshAgenda() { if (!agendaProc.running) agendaProc.running = true; }
    Process {
        id: agendaProc
        command: [root.scripts + "/agenda.sh", "soon", root._agendaStamp]
        stdout: StdioCollector {
            onStreamFinished: {
                const list = [], lines = text.trim().split("\n"), stamp = lines.pop();
                if (!stamp.startsWith("#")) return;          // nothing new, or khal failed
                let day = "";
                for (const line of lines) {
                    if (line.startsWith("@")) { day = line.slice(1); continue; }
                    const [date, time, ...title] = line.split("\t");
                    if (title.length) list.push({ day: day, date: date, time: time, title: title.join(" ") });
                }
                root.events = list;
                root._agendaStamp = stamp.slice(1);
            }
        }
    }

    function parse(json) {
        try { return JSON.parse(json); } catch (e) { return {}; }
    }
    // Text without its markup, which notifications can have.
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
    // They can change without the bar, so they are checked now and then, and by what
    // shows them: as it appears, and every few seconds until it goes.
    property real _checked: 0            // when, in ms
    function check() { if (Date.now() - _checked > 2000) refresh(); }
    function refresh() {
        _checked = Date.now();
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
        running: true
        interval: 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshAgenda()
    }
    Timer {
        running: true
        interval: 120000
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
        running: true
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: { wiredFile.reload(); wifiFile.reload(); }
    }

    // ── Headphones ──
    property bool headphones: false
    Process {
        running: true
        command: ["pactl", "subscribe"]
        environment: ({ LC_ALL: "C" })
        stdout: SplitParser {
            onRead: line => { if (/on (card|server) /.test(line)) portTimer.restart(); }
        }
        onRunningChanged: if (!running) resubscribe.start()
        id: subscribeProc
    }
    Timer {
        id: resubscribe
        interval: 5000
        onTriggered: subscribeProc.running = true
    }
    Timer {
        id: portTimer
        interval: 200
        running: true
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
