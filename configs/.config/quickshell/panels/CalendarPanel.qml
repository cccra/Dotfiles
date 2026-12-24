import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.widgets

// Clock, month calendar and agenda. Events come from khal, which reads the
// Nextcloud calendars that vdirsyncer syncs to ~/.local/share/calendars.
// Scroll or use the arrows to change month; click the month title for today;
// click a day to list its events, click it again for the upcoming list.
Panel {
    id: panel
    edge: "left"
    panelWidth: 320

    readonly property string agenda: Status.scripts + "/agenda.sh"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    property int year: clock.date.getFullYear()
    property int month: clock.date.getMonth()
    property string selected: ""            // ISO date, or "" for upcoming
    property var events: ({})               // ISO date -> [{start, end, title, location, calendar, color}]
    property bool loaded: false

    function iso(d) {
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }
    function addDays(d, n) {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate() + n);
    }
    function resetMonth() {
        year = clock.date.getFullYear();
        month = clock.date.getMonth();
        selected = "";
    }
    function shift(delta: int) {
        const d = new Date(year, month + delta, 1);
        year = d.getFullYear();
        month = d.getMonth();
        turning.restart();
    }
    // The events are read once the month stays put.
    Timer {
        id: turning
        interval: 150
        onTriggered: panel.refresh()
    }

    onShownChanged: if (shown) { resetMonth(); refresh(); agendaView.contentY = 0; choosing = false; }

    // ── Event loading ──
    // One query covers the visible grid plus the next two weeks.
    function refresh() {
        const today = new Date(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate());
        const gridStart = addDays(new Date(year, month, 1), -grid.offset);
        const start = gridStart < today ? gridStart : today;
        const end = new Date(Math.max(addDays(gridStart, 42), addDays(today, 14)));
        const days = Math.round((end - start) / 86400000);
        khal.command = [agenda, "list", iso(start), String(days)];
        colourProc.running = false;
        colourProc.running = true;
    }
    function loadEvents() {
        khal.running = false;
        khal.running = true;
    }

    Process {
        id: khal
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                let day = "";
                for (const line of text.split("\n")) {
                    if (line.startsWith("@")) {
                        day = line.slice(1).trim();
                        map[day] = [];
                    } else if (day && line.trim()) {
                        const [start, end, title, location, calendar] = line.split("\t");
                        map[day].push({ start: start, end: end, title: title, location: location || "",
                                        calendar: calendar || "", color: panel.colours[calendar] || "" });
                    }
                }
                panel.events = map;
                panel.loaded = true;
            }
        }
    }

    // Calendars with events: [{name, colour, hidden}], plus name -> colour.
    // Loaded before events so they can be tinted.
    property var calendars: []
    property var colours: ({})
    property bool choosing: false           // showing the calendar picker instead of the agenda
    Process {
        id: colourProc
        command: [panel.agenda, "calendars"]
        stdout: StdioCollector {
            onStreamFinished: {
                const list = [], map = {};
                for (const line of text.trim().split("\n")) {
                    const [name, colour, hidden] = line.split("\t");
                    if (!name) continue;
                    list.push({ name: name, colour: colour || "", hidden: hidden === "1" });
                    if (colour) map[name] = colour;
                }
                panel.calendars = list;
                panel.colours = map;
                panel.loadEvents();
            }
        }
    }

    Process {
        id: toggleCal
        onExited: { panel.refresh(); Status.refreshAgenda(); }
    }
    function toggleCalendar(name: string) {
        if (toggleCal.running) return;
        // Flip it in the list straight away; the refresh confirms it.
        calendars = calendars.map(c => c.name === name ? Object.assign({}, c, { hidden: !c.hidden }) : c);
        toggleCal.command = [agenda, "toggle", name];
        toggleCal.running = true;
    }

    Process {
        id: sync
        command: [panel.agenda, "sync"]
        onExited: { panel.refresh(); Status.refreshAgenda(); }
    }

    // The rows shown under the grid.
    readonly property var agendaRows: {
        const rows = [];
        if (selected) {
            for (const e of (events[selected] || [])) rows.push({ day: "", ev: e });
            return rows;
        }
        const today = new Date(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate());
        const nowTime = Qt.formatTime(clock.date, "HH:mm");
        for (let i = 0; i < 14 && rows.length < 12; i++) {
            const d = addDays(today, i);
            const label = i === 0 ? "Today" : i === 1 ? "Tomorrow" : Qt.formatDate(d, "ddd d MMM");
            let first = true;
            for (const e of (events[iso(d)] || [])) {
                // Hide today's timed events that have already ended.
                if (i === 0 && e.end && e.end < nowTime) continue;
                if (rows.length >= 12) break;
                rows.push({ day: first ? label : "", ev: e });
                first = false;
            }
        }
        return rows;
    }

    // ── Clock ──
    Item {
        width: parent.width
        height: clockCol.implicitHeight
        Column {
            id: clockCol
            spacing: 2
            Txt {
                text: Qt.formatTime(clock.date, "HH:mm")
                font.pixelSize: 44
                font.bold: true
                color: Theme.accent
            }
            Txt {
                text: Qt.formatDate(clock.date, "dddd d MMMM yyyy")
                color: Theme.dim
            }
        }
        IconBtn {
            anchors.right: syncBtn.left
            anchors.rightMargin: 4
            anchors.top: parent.top
            icon: "󰏌"                  // the whole app
            onClicked: { Panels.close(); Panels.run("$HOME/.local/bin/thunderbird-window calendar"); }
        }
        IconBtn {
            id: syncBtn
            anchors.right: parent.right
            anchors.top: parent.top
            icon: "󰑐"
            enabled: !sync.running
            rotation: sync.running ? 360 : 0
            RotationAnimation on rotation {
                running: sync.running
                loops: Animation.Infinite
                from: 0; to: 360; duration: 900
            }
            onClicked: sync.running = true
        }
    }

    // ── Month header ──
    Item {
        width: parent.width
        height: Theme.control
        IconBtn {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            icon: "󰅁"
            onClicked: panel.shift(-1)
        }
        Txt {
            anchors.centerIn: parent
            text: Qt.formatDate(new Date(panel.year, panel.month, 1), "MMMM yyyy")
            font.bold: true
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { panel.resetMonth(); panel.refresh(); }
            }
        }
        IconBtn {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            icon: "󰅂"
            onClicked: panel.shift(1)
        }
    }

    // ── Grid ──
    Grid {
        id: grid
        width: parent.width
        columns: 7
        readonly property real cell: width / 7
        // Monday-first offset of the 1st of the month.
        readonly property int offset: (new Date(panel.year, panel.month, 1).getDay() + 6) % 7

        Repeater {
            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
            Txt {
                required property string modelData
                required property int index
                width: grid.cell
                height: 22
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.pixelSize: 10
                color: index >= 5 ? Theme.accent : Theme.dim
            }
        }

        Repeater {
            model: 42
            Rectangle {
                id: cell
                required property int index
                readonly property date day: new Date(panel.year, panel.month, 1 - grid.offset + index)
                readonly property string key: panel.iso(day)
                readonly property bool inMonth: day.getMonth() === panel.month
                readonly property bool today: key === panel.iso(clock.date)
                readonly property bool isSelected: key === panel.selected
                // One dot per calendar with events that day, in the calendar's colour.
                readonly property var colors: [...new Set((panel.events[key] || []).map(e => e.color || Theme.accent))].slice(0, 4)

                width: grid.cell
                height: 30
                radius: 15
                color: today ? "transparent" : (isSelected ? Theme.surfaceHi : (dayMouse.containsMouse ? Theme.surface : "transparent"))

                Cookie {
                    visible: cell.today
                    anchors.centerIn: parent
                    width: 34
                    height: 34
                    lobes: 8
                }
                Txt {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -2
                    text: cell.day.getDate()
                    font.bold: cell.today || cell.isSelected
                    color: cell.today ? Theme.ink : (cell.inMonth ? Theme.fg : Theme.dim)
                    opacity: cell.inMonth || cell.today ? 1 : 0.5
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 3
                    spacing: 2
                    Repeater {
                        model: cell.colors
                        Rectangle {
                            required property string modelData
                            width: 4
                            height: 4
                            radius: 2
                            color: modelData
                            border.width: cell.today ? 1 : 0
                            border.color: Theme.ink
                        }
                    }
                }
                MouseArea {
                    id: dayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.selected = cell.isSelected ? "" : cell.key
                }
            }
        }

        WheelNotches {
            id: notches
            swipe: 0.2                   // a swipe turns a few months, not a year
        }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: e => {
                const turned = notches.take(e);
                if (turned) panel.shift(-turned);
            }
        }
    }

    // ── Agenda ──
    Rectangle {
        width: parent.width
        height: 1
        color: Theme.border
    }

    PanelHeader {
        title: panel.choosing ? "Calendars"
             : panel.selected ? Qt.formatDate(new Date(panel.selected + "T00:00"), "dddd d MMMM") : "Upcoming"
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "Week " + isoWeek(clock.date)
            font.pixelSize: Theme.small
            color: Theme.dim
            function isoWeek(d) {
                const t = new Date(d.getFullYear(), d.getMonth(), d.getDate());
                t.setDate(t.getDate() + 3 - (t.getDay() + 6) % 7);
                const w1 = new Date(t.getFullYear(), 0, 4);
                return 1 + Math.round(((t - w1) / 86400000 - 3 + (w1.getDay() + 6) % 7) / 7);
            }
        }
        IconBtn {
            icon: panel.calendars.some(c => c.hidden) ? "󰈉" : "󰈈"
            highlight: panel.choosing
            onClicked: panel.choosing = !panel.choosing
        }
    }

    // ── Calendar picker: click a calendar to hide or show it ──
    Column {
        visible: panel.choosing
        width: parent.width
        spacing: 2

        Repeater {
            model: panel.calendars
            Rectangle {
                id: calRow
                required property var modelData
                width: parent.width
                height: 30
                radius: Theme.radiusInner
                color: calMouse.containsMouse ? Theme.surface : "transparent"

                Rectangle {
                    id: swatch
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    height: 10
                    radius: 5
                    color: calRow.modelData.hidden ? "transparent" : (calRow.modelData.colour || Theme.accent)
                    border.width: 2
                    border.color: calRow.modelData.colour || Theme.accent
                }
                Txt {
                    anchors.left: swatch.right
                    anchors.leftMargin: 10
                    anchors.right: eye.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: calRow.modelData.name
                    color: calRow.modelData.hidden ? Theme.dim : Theme.fg
                    font.strikeout: calRow.modelData.hidden
                }
                Txt {
                    id: eye
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: calRow.modelData.hidden ? "󰈉" : "󰈈"
                    color: calRow.modelData.hidden ? Theme.dim : Theme.fg
                }
                MouseArea {
                    id: calMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.toggleCalendar(calRow.modelData.name)
                }
            }
        }
    }

    // The agenda scrolls within whatever height the screen leaves below the grid.
    Flickable {
        id: agendaView
        visible: !panel.choosing
        width: parent.width
        height: Math.min(agendaCol.implicitHeight, Math.max(120, (panel.screen ? panel.screen.height : 720) - 470))
        contentHeight: agendaCol.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: agendaCol
            width: agendaView.width
            spacing: Theme.spacing

            Txt {
                visible: panel.agendaRows.length === 0
                width: parent.width
                color: Theme.dim
                text: !panel.loaded ? "Loading…" : (panel.selected ? "No events" : "Nothing in the next two weeks")
            }

            Repeater {
                model: panel.agendaRows
                Column {
                    id: row
                    required property var modelData
                    width: parent.width
                    spacing: 4

                    Txt {
                        visible: row.modelData.day !== ""
                        topPadding: 2
                        text: row.modelData.day
                        font.pixelSize: 10
                        color: Theme.accent
                    }
                    Item {
                        width: parent.width
                        height: Math.max(timeCol.implicitHeight, info.implicitHeight)
                        Rectangle {
                            id: stripe
                            width: 3
                            height: parent.height
                            radius: 2
                            color: row.modelData.ev.color || Theme.accent
                        }
                        Column {
                            id: timeCol
                            anchors.left: stripe.right
                            anchors.leftMargin: 8
                            width: 44
                            Txt { text: row.modelData.ev.start || "all day"; font.pixelSize: 11 }
                            Txt { text: row.modelData.ev.end; font.pixelSize: 10; color: Theme.dim; visible: text !== "" }
                        }
                        Column {
                            id: info
                            anchors.left: timeCol.right
                            anchors.leftMargin: 8
                            anchors.right: parent.right
                            Txt { width: parent.width; text: row.modelData.ev.title }
                            Txt {
                                width: parent.width
                                text: [row.modelData.ev.location, row.modelData.ev.calendar].filter(s => s).join("  ·  ")
                                font.pixelSize: 10
                                color: Theme.dim
                                visible: text !== ""
                            }
                        }
                    }
                }
            }
        }
    }
}
