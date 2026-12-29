import QtQuick
import Quickshell
import qs.services
import qs.widgets

// The time, a month and what is planned. Scroll or use the arrows to change month, and
// click its name to return to this one. Click a day to list its events, and again for
// what is coming up. Click an event to see all of it. services/Calendar.qml reads the events.
Panel {
    id: root

    property int year: today.getFullYear()       // the month on show
    property int month: today.getMonth()         // 0 is January
    property string selected: ""                 // the day whose events are listed, as "2026-12-24", or ""
    property bool choosing: false                // which calendars to show, in place of the events

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    readonly property date today: new Date(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate())

    onShownChanged: {
        if (!shown) return;
        choosing = false;
        showThisMonth();
        agenda.startOver();
        showAsked();
    }
    Connections {
        target: Calendar
        function onAskedChanged() { if (root.shown) root.showAsked(); }
    }
    // An event from the launcher or the bar, among the others of its day.
    function showAsked() {
        const key = Calendar.asked;
        if (!key) return;
        Calendar.asked = "";
        choosing = false;
        const day = key.split(" ")[0];
        const [itsYear, itsMonth] = day.split("-").map(Number);
        year = itsYear;
        month = itsMonth - 1;
        selected = day;
        readEvents();
        agenda.expanded = key;
    }
    function showThisMonth() {
        year = today.getFullYear();
        month = today.getMonth();
        selected = "";
        readEvents();
    }
    function changeMonth(by: int) {
        const first = new Date(year, month + by, 1);         // which also gets the year right
        year = first.getFullYear();
        month = first.getMonth();
        turning.restart();
    }
    // The events are read once the month stays put.
    Timer {
        id: turning
        interval: 150
        onTriggered: root.readEvents()
    }
    // One reading covers the days on show and the coming two weeks.
    function readEvents() {
        const addDays = (day, count) => new Date(day.getFullYear(), day.getMonth(), day.getDate() + count);
        const start = new Date(Math.min(grid.firstDay, today));
        const end = new Date(Math.max(addDays(grid.firstDay, grid.dayCount), addDays(today, agenda.daysAhead)));
        Calendar.readDays(start, Math.round((end - start) / 86400000));      // milliseconds in a day
    }

    // The number of the week, by ISO 8601: week 1 is the one with 4 January in it.
    function weekNumber(day: date): int {
        const thursday = new Date(day.getFullYear(), day.getMonth(), day.getDate());
        thursday.setDate(thursday.getDate() + 3 - (thursday.getDay() + 6) % 7);
        const fourth = new Date(thursday.getFullYear(), 0, 4);
        return 1 + Math.round(((thursday - fourth) / 86400000 - 3 + (fourth.getDay() + 6) % 7) / 7);
    }

    // ── Time ──
    Item {
        width: parent.width
        height: time.implicitHeight
        Column {
            id: time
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
        Row {
            anchors.right: parent.right
            spacing: 4
            IconBtn {
                icon: "󰏌"                // the whole app
                onClicked: {
                    Panels.close();
                    Commands.calendarApp();
                }
            }
            SyncBtn {
                syncing: Calendar.syncing
                onClicked: Calendar.sync()
            }
        }
    }

    // ── Month ──
    Item {
        width: parent.width
        height: Theme.buttonSize
        IconBtn {
            anchors.left: parent.left
            icon: "󰅁"
            onClicked: root.changeMonth(-1)
        }
        Txt {
            anchors.centerIn: parent
            text: Qt.formatDate(new Date(root.year, root.month, 1), "MMMM yyyy")
            font.bold: true
            ClickArea { onClicked: root.showThisMonth() }
        }
        IconBtn {
            anchors.right: parent.right
            icon: "󰅂"
            onClicked: root.changeMonth(1)
        }
    }
    MonthGrid {
        id: grid
        width: parent.width
        year: root.year
        month: root.month
        today: root.today
        selected: root.selected
        onChosen: day => {
            root.choosing = false;
            root.selected = day === root.selected ? "" : day;
        }
        onTurned: months => root.changeMonth(months)
    }

    // ── What is planned, or the calendars to choose from ──
    Rectangle {
        width: parent.width
        height: 1
        color: Theme.border
    }
    PanelHeader {
        title: root.choosing ? "Calendars"
             : root.selected ? Qt.formatDate(new Date(root.selected + "T00:00"), "dddd d MMMM") : "Upcoming"
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "Week " + root.weekNumber(root.today)
            font.pixelSize: Theme.fontSmall
            color: Theme.dim
        }
        IconBtn {
            icon: Calendar.calendars.some(calendar => calendar.hidden) ? "󰈉" : "󰈈"
            highlight: root.choosing
            onClicked: root.choosing = !root.choosing
        }
    }
    CalendarPicker {
        visible: root.choosing
        width: parent.width
    }
    AgendaList {
        id: agenda
        visible: !root.choosing
        width: parent.width
        // Whatever height the screen leaves below the month.
        height: Math.min(contentHeight, Math.max(120, root.screenHeight - 470))
        now: clock.date
        day: root.selected
    }
}
