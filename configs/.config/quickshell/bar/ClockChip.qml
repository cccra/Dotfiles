import QtQuick
import Quickshell
import qs.services

// The time and the date. A click opens the calendar.
BarChip {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    BarItem {
        // HH, mm, ddd and dd stand for 14, 05, Thu and 24, and \n starts a new line.
        label: Qt.formatDateTime(clock.date, BarMode.vertical ? "HH\nmm\n\nddd\ndd" : "HH:mm  ddd dd")
        bold: true
        onClicked: root.togglePanel("calendar")
    }
}
