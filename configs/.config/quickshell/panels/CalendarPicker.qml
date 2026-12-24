import QtQuick
import qs.services
import qs.widgets

// The calendars in their colours. A click hides one everywhere, or shows it again.
Column {
    id: root

    spacing: 2

    Repeater {
        model: Calendar.calendars
        Rectangle {
            id: line
            required property var modelData
            readonly property bool off: modelData.hidden
            readonly property color tint: modelData.color || Theme.accent

            width: root.width
            height: 30
            radius: Theme.radiusInner
            color: mouse.containsMouse ? Theme.surface : "transparent"

            Rectangle {
                id: dot
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 10
                radius: 5
                color: line.off ? "transparent" : line.tint
                border.width: 2
                border.color: line.tint
            }
            Txt {
                anchors.left: dot.right
                anchors.leftMargin: 10
                anchors.right: eye.left
                anchors.verticalCenter: parent.verticalCenter
                text: line.modelData.name
                font.strikeout: line.off
                color: line.off ? Theme.dim : Theme.fg
            }
            Txt {
                id: eye
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: line.off ? "󰈉" : "󰈈"
                color: line.off ? Theme.dim : Theme.fg
            }
            ClickArea {
                id: mouse
                onClicked: Calendar.toggleCalendar(line.modelData.name)
            }
        }
    }
}
