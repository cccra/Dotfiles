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

    // The key of an event that the panel is to show whole, as it opens or while it is open.
    // An event has one for each of its days, which starts with that day.
    property string asked: ""
    function _keyOf(day: string, start: string, uid: string, calendar: string): string {
        return [day, start, uid, calendar].join(" ");
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ── Today and tomorrow, for the bar ──
    // Read again only when the calendars or the day change. Which of the events is
    // next follows from the time.
    property var soon: []                // [{ key, day, date, time, title }], where time is "" for all day
    property string _stamp: ""           // of the calendars as last read

    // The next event within 12 hours, or null when nothing is close.
    readonly property var next: {
        const now = clock.date;
        const from = Qt.formatDateTime(now, "yyyy-MM-dd HH:mm");
        const until = Qt.formatDateTime(new Date(now.getTime() + 12 * 3600000), "yyyy-MM-dd HH:mm");
        return soon.find(event => {
            const start = event.date + " " + event.time;
            return event.time && start > from && start <= until;
        }) ?? null;
    }
    // All of today and tomorrow, under the name of the day.
    readonly property string soonTip: {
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
                    const [date, time, uid, calendar, ...title] = line.split("\t");
                    if (title.length) events.push({
                        key: root._keyOf(day, time, uid, calendar), day: day, date: date, time: time, title: title.join(" ")
                    });
                }
                root.soon = events;
                root._stamp = stamp.slice(1);
            }
        }
    }

    // ── What `agenda.sh list` prints ──
    // [{ key, day, start, end, firstDay, lastDay, duration, title, location, calendar, cancelled,
    // repeats, organizer, attendees, url, notes }], where start and end are "" for all day.
    function _eventsIn(text: string): var {
        const events = [];
        let day = "";
        for (const part of text.split("\x1e")) {
            const record = part.replace(/^\n/, "");
            if (record.startsWith("@")) {
                day = record.slice(1);
                continue;
            }
            const fields = record.split("\x1f");
            if (fields.length < 15) continue;                // what is after the last one
            const [uid, start, end, firstDay, lastDay, duration, title, location, calendar,
                   status, repeats, organizer, attendees, url, notes] = fields;
            events.push({
                key: _keyOf(day, start, uid, calendar), day: day, start: start, end: end,
                firstDay: firstDay, lastDay: lastDay, duration: duration,
                title: title, location: location, calendar: calendar,
                cancelled: status.trim() === "CANCELLED", repeats: repeats,
                organizer: organizer, attendees: attendees, url: url, notes: notes
            });
        }
        return events;
    }

    // ── The coming months, for the launcher ──
    // Each event once, on the first day that it has from today.
    property var coming: []              // as from _eventsIn()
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
                const known = new Set();
                root.coming = root._eventsIn(text).filter(event => {
                    if (!event.title || known.has(event.title)) return false;
                    known.add(event.title);
                    return true;
                });
            }
        }
    }

    // ── The weeks in the calendar panel ──
    property var events: ({})            // "2026-12-24" -> those of that day, as from _eventsIn(), and with a color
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
                for (const event of root._eventsIn(text)) {
                    event.color = colors[event.calendar] || "";
                    if (!events[event.day]) events[event.day] = [];
                    events[event.day].push(event);
                }
                root.events = events;
                root.loaded = true;
            }
        }
    }

    // ── In words ──
    // When it is: "Tuesday 29 December, 1 h 30 min", or from when to when if it takes several days.
    function whenText(event: var): string {
        const long = day => Qt.formatDate(new Date(day + "T00:00"), "dddd d MMMM");
        const short = day => Qt.formatDate(new Date(day + "T00:00"), "ddd d MMM");
        if (event.firstDay !== event.lastDay)
            return [short(event.firstDay), event.start].join(" ").trim() + " – " + [short(event.lastDay), event.end].join(" ").trim();
        if (!event.start) return long(event.firstDay) + ", all day";
        // khal has it as "1h 30m".
        const length = event.duration.replace(/(\d+)h/, "$1 h").replace(/(\d+)m\b/, "$1 min");
        return long(event.firstDay) + (event.start === event.end ? "" : ", " + length);
    }
    // How it repeats, from its RRULE: "Every 2 weeks on Mon, Wed until 3 March 2027".
    function repeatText(rule: string): string {
        const parts = {};
        for (const part of rule.split(";")) {
            const [name, value] = part.split("=");
            parts[name] = value;
        }
        const unit = { DAILY: "day", WEEKLY: "week", MONTHLY: "month", YEARLY: "year" }[parts.FREQ];
        if (!unit) return rule ? "Repeats" : "";
        const count = Number(parts.INTERVAL || 1);
        let text = count === 1 ? "Every " + unit : "Every " + count + " " + unit + "s";
        const names = { MO: "Mon", TU: "Tue", WE: "Wed", TH: "Thu", FR: "Fri", SA: "Sat", SU: "Sun" };
        const places = { "1": "first ", "2": "second ", "3": "third ", "4": "fourth ", "5": "fifth ", "-1": "last " };
        const days = (parts.BYDAY || "").split(",").filter(day => day);
        if (days.join() === "MO,TU,WE,TH,FR" && unit === "week" && count === 1) text = "Every weekday";
        else if (days.length) text += " on " + days.map(day => {
            const place = places[day.slice(0, -2)];
            return (place ? "the " + place : "") + names[day.slice(-2)];
        }).join(", ");
        if (parts.COUNT) return text + ", " + parts.COUNT + " times";
        if (!parts.UNTIL) return text;
        const [, year, month, date] = parts.UNTIL.match(/^(\d{4})(\d\d)(\d\d)/);
        return text + " until " + Qt.formatDate(new Date(year, month - 1, date), "d MMMM yyyy");
    }
    // Who is in it, or "" if it is nobody else's concern.
    function peopleText(event: var): string {
        const [, name, address] = event.organizer.match(/^(.*) \((.*)\)$/) || [, event.organizer, event.organizer];
        const others = event.attendees.split(", ").filter(person => person && person !== address);
        return [name && "By " + name, others.length && "with " + others.join(", ")].filter(part => part).join(", ");
    }
    // The address of the call that it is, or "".
    readonly property var _call: /https:\/\/(meet\.google\.com|teams\.(microsoft|live)\.com|([\w-]+\.)?zoom\.us\/(j|my)|meet\.jit\.si|whereby\.com|[^\s\/<>"]+(\/index\.php)?\/call)\/[^\s<>"]+/
    function callIn(event: var): string {
        const found = [event.location, event.url, event.notes].join("\n").match(_call);
        return found ? found[0].replace(/[.,;)\]]+$/, "") : "";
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
