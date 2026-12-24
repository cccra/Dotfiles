import QtQuick
import qs.services
import qs.widgets

// The days of a month in weeks from Monday, with the ends of the months around it. A
// day has a dot for each calendar with events on it.
Grid {
    id: root

    property int year
    property int month                   // 0 is January
    property date today
    property string selected: ""         // the day that stands out, as "2026-12-24"
    signal chosen(day: string)           // a click on a day
    signal turned(months: int)           // by the wheel: above 0 is to later months

    readonly property int dayCount: 6 * 7
    // The Monday it starts with: getDay() is 0 on Sunday, and a day before the first of
    // the month lies in the month before it.
    readonly property int _daysBefore: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property date firstDay: new Date(year, month, 1 - _daysBefore)

    columns: 7
    readonly property real _cellWidth: width / columns

    Repeater {
        model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
        Txt {
            required property string modelData
            required property int index
            width: root._cellWidth
            height: 22
            horizontalAlignment: Text.AlignHCenter
            text: modelData
            font.pixelSize: Theme.fontSmall
            color: index >= 5 ? Theme.accent : Theme.dim
        }
    }

    Repeater {
        model: root.dayCount
        Rectangle {
            id: cell

            required property int index
            readonly property date day: new Date(root.year, root.month, 1 - root._daysBefore + index)
            readonly property string name: Qt.formatDate(day, "yyyy-MM-dd")
            readonly property bool inMonth: day.getMonth() === root.month
            readonly property bool isToday: day.getTime() === root.today.getTime()
            readonly property bool isSelected: name === root.selected
            // Of the calendars with events that day, each once.
            readonly property var colors: {
                const colors = (Calendar.events[name] || []).map(event => event.color || Theme.accent);
                return [...new Set(colors)].slice(0, 4);
            }

            width: root._cellWidth
            height: 30
            radius: height / 2
            color: isToday ? "transparent"
                 : isSelected ? Theme.surfaceHi
                 : mouse.containsMouse ? Theme.surface : "transparent"

            Cookie {
                visible: cell.isToday
                anchors.centerIn: parent
                width: 34
                height: 34
                lobes: 8
            }
            Txt {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -2
                text: cell.day.getDate()
                font.bold: cell.isToday || cell.isSelected
                color: cell.isToday ? Theme.ink : cell.inMonth ? Theme.fg : Theme.dim
                opacity: cell.inMonth || cell.isToday ? 1 : 0.5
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
                        border.width: cell.isToday ? 1 : 0
                        border.color: Theme.ink
                    }
                }
            }
            ClickArea {
                id: mouse
                onClicked: root.chosen(cell.name)
            }
        }
    }

    WheelNotches {
        id: notches
        swipe: 0.2                       // a swipe turns a few months, not a year
    }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const steps = notches.take(event);
            if (steps) root.turned(-steps);
        }
    }
}
