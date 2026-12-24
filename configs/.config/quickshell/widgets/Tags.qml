import QtQuick
import qs.services

// Tags side by side, over as many lines as they need, with the ones in use filled in.
Flow {
    id: root

    property var options: []             // [{ name, label }]
    property var used: []                // names
    signal chosen(name: string)

    spacing: 6
    Repeater {
        model: root.options
        Rectangle {
            id: tag
            required property var modelData
            readonly property bool on: root.used.includes(modelData.name)
            width: label.implicitWidth + 16
            height: 22
            radius: on ? 7 : height / 2
            color: on ? Theme.fill : mouse.containsMouse ? Theme.surfaceHi : Theme.surface
            Txt {
                id: label
                anchors.centerIn: parent
                text: tag.modelData.label
                textFormat: Text.PlainText
                font.pixelSize: Theme.fontSmall
                color: tag.on ? Theme.ink : Theme.fg
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.chosen(tag.modelData.name)
            }
        }
    }
}
