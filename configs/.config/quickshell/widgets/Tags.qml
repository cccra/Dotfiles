import QtQuick
import qs.services

// Tags side by side, over as many lines as they need, with the ones in use filled in.
Flow {
    id: root

    property var options: []             // [{ name, label }]
    property var used: []                // the names of the ones in use
    property bool onCard: false          // lighter, to stand out from a card
    signal chosen(name: string)

    spacing: 6

    Repeater {
        model: root.options
        Rectangle {
            id: tag
            required property var modelData
            readonly property bool inUse: root.used.includes(modelData.name)

            width: label.implicitWidth + 16
            height: 22
            radius: inUse ? 7 : height / 2
            color: {
                if (inUse) return Theme.fill;
                if (root.onCard) return mouse.containsMouse ? Theme.accentTrack : Theme.surfaceHi;
                return mouse.containsMouse ? Theme.surfaceHi : Theme.surface;
            }

            Txt {
                id: label
                anchors.centerIn: parent
                text: tag.modelData.label
                textFormat: Text.PlainText
                font.pixelSize: Theme.fontSmall
                color: tag.inUse ? Theme.ink : Theme.fg
            }
            ClickArea {
                id: mouse
                onClicked: root.chosen(tag.modelData.name)
            }
        }
    }
}
