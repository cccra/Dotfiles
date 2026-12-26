pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Calendar events. scripts/agenda.sh reads them with khal, from the files that
// vdirsyncer syncs with Nextcloud. There are two readings of them: today and
// tomorrow for the bar, and the weeks that the calendar panel asks for.
Singleton {
    id: root

    readonly property string script: Utils.scripts + "/agenda.sh"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ── Today and tomorrow, for the bar ──
    // Read again only when the calendars or the day change. Which of the events is
    // next follows from the time.
    property var soon: []                // [{ day, date, time, title }], where time is "" for all day
    property string _stamp: ""           // of the calendars as last read

    // The next event within 12 hours, as "14:00 Title", or "" when nothing is close.
    readonly property string nextEvent: {
        const now = clock.date;
        const from = Qt.formatDateTime(now, "yyyy-MM-dd HH:mm");
        const until = Qt.formatDateTime(new Date(now.getTime() + 12 * 3600000), "yyyy-MM-dd HH:mm");
        const next = soon.find(event => {
            const start = event.date + " " + event.time;
            return event.time && start > from && start <= until;
        });
        return next ? next.time + " " + [...next.title].slice(0, 28).join("") : "";
    }
    // All of them, under the name of the day.
    readonly property string nextEventTip: {
        const today = Qt.formatDate(clock.date, "yyyy-MM-dd");
        const lines = [];
        let day = "";
        for (const event of soon) {
            if (event.day !== day) {
                day = event.day;
                lines.push(day === today ? "Today" : "Tomorrow");
            }
            lines.push(event.time ? event.time + " " + event.title : event.title);
        }
        return lines.join("\n");
    }

    function readSoon() {
        if (!soonProcess.running) soonProcess.running = true;
    }
    Timer {
        running: true
        interval: 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.readSoon()
    }
    Process {
        id: soonProcess
        command: [root.script, "soon", root._stamp]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                const stamp = lines.pop();
                if (!stamp.startsWith("#")) return;          // nothing new, or khal failed
                const events = [];
                let day = "";
                for (const line of lines) {
                    if (line.startsWith("@")) {
                        day = line.slice(1);
                        continue;
                    }
                    const [date, time, ...title] = line.split("\t");
                    if (title.length) events.push({ day: day, date: date, time: time, title: title.join(" ") });
                }
                root.soon = events;
                root._stamp = stamp.slice(1);
            }
        }
    }

    // ── The coming months, for the launcher ──
    // Each event once, on the first day that it has from today.
    property var coming: []              // [{ day, start, title, location, calendar }]
    property real _comingRead: 0         // when, in ms
    function readComing() {
        if (comingProcess.running || Date.now() - _comingRead < 300000) return;
        _comingRead = Date.now();
        comingProcess.running = true;
    }
    Process {
        id: comingProcess
        command: [root.script, "list", Qt.formatDate(clock.date, "yyyy-MM-dd"), "92"]
        stdout: StdioCollector {
            onStreamFinished: {
                const events = [];
                const known = new Set();
                let day = "";
                for (const line of text.split("\n")) {
                    if (line.startsWith("@")) {
                        day = line.slice(1).trim();
                        continue;
                    }
                    const [start, , title, location, calendar] = line.split("\t");
                    if (!title || known.has(title)) continue;
                    known.add(title);
                    events.push({ day: day, start: start, title: title, location: location || "", calendar: calendar || "" });
                }
                root.coming = events;
            }
        }
    }

    // ── The weeks in the calendar panel ──
    property string asked: ""            // a day that the panel is to show as it opens
    property var events: ({})            // "2026-12-24" -> [{ start, end, title, location, calendar, color }]
    property bool loaded: false
    property var calendars: []           // [{ name, color, hidden }], those that have events

    property string _firstDay: ""        // what was asked for last
    property int _dayCount: 0

    // Read the events of `dayCount` days. The calendars come first, for their colours.
    function readDays(firstDay: date, dayCount: int) {
        _firstDay = Qt.formatDate(firstDay, "yyyy-MM-dd");
        _dayCount = dayCount;
        _readAgain();
    }
    function _readAgain() {
        if (!_dayCount) return;
        calendarsProcess.running = false;
        calendarsProcess.running = true;
    }
    Process {
        id: calendarsProcess
        command: [root.script, "calendars"]
        stdout: StdioCollector {
            onStreamFinished: {
                const calendars = [];
                for (const line of text.trim().split("\n")) {
                    const [name, color, hidden] = line.split("\t");
                    if (name) calendars.push({ name: name, color: color || "", hidden: hidden === "1" });
                }
                root.calendars = calendars;
                eventsProcess.running = false;
                eventsProcess.running = true;
            }
        }
    }
    Process {
        id: eventsProcess
        command: [root.script, "list", root._firstDay, String(root._dayCount)]
        stdout: StdioCollector {
            onStreamFinished: {
                const colors = {};
                for (const calendar of root.calendars) colors[calendar.name] = calendar.color;
                const events = {};
                let day = "";
                for (const line of text.split("\n")) {
                    if (line.startsWith("@")) {
                        day = line.slice(1).trim();
                        events[day] = [];
                    } else if (day && line.trim()) {
                        const [start, end, title, location, calendar] = line.split("\t");
                        events[day].push({
                            start: start, end: end, title: title, location: location || "",
                            calendar: calendar || "", color: colors[calendar] || ""
                        });
                    }
                }
                root.events = events;
                root.loaded = true;
            }
        }
    }

    // ── Changes ──
    readonly property bool syncing: syncProcess.running
    function sync() {
        syncProcess.running = true;
    }
    Process {
        id: syncProcess
        command: [root.script, "sync"]
        onExited: root._readAll()
    }

    // Hide a calendar everywhere, or show it again.
    function toggleCalendar(name: string) {
        if (toggleProcess.running) return;
        // It changes in the list straight away, and the reading that follows confirms it.
        calendars = calendars.map(calendar => calendar.name !== name ? calendar
            : { name: name, color: calendar.color, hidden: !calendar.hidden });
        toggleProcess.command = [script, "toggle", name];
        toggleProcess.running = true;
    }
    Process {
        id: toggleProcess
        onExited: root._readAll()
    }

    function _readAll() {
        _comingRead = 0;
        readSoon();
        _readAgain();
    }
}
