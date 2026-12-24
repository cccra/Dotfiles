import QtQuick
import qs.services
import qs.widgets

// The battery, and the power mode below it.
Rectangle {
    id: root

    readonly property int readingHeight: 64

    implicitHeight: readingHeight + (mode.visible ? mode.height + Theme.cardPad : 0)
    radius: Theme.radiusInner
    color: Theme.surface

    Item {
        width: parent.width
        height: root.readingHeight
        Txt {
            id: percentage
            x: Theme.cardPad
            anchors.verticalCenter: parent.verticalCenter
            text: Battery.percent + "%"
            font.pixelSize: 24
            font.bold: true
            color: Battery.charging ? Theme.green : Battery.critical ? Theme.red : Theme.fg
        }
        Column {
            anchors.left: percentage.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: Theme.cardPad
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Txt {
                width: parent.width
                text: [Battery.status, Battery.timeLeft].filter(part => part).join("  ·  ")
            }
            Txt {
                width: parent.width
                text: [
                    Battery.watts > 0 ? Battery.watts.toFixed(1) + " W" : "",
                    "health " + Math.round(Battery.health * 100) + "%",
                    Battery.cycles + " cycles"
                ].filter(part => part).join("  ·  ")
                font.pixelSize: Theme.fontSmall
                color: Theme.dim
            }
        }
    }
    PowerSwitch {
        id: mode
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.cardPad
        color: Theme.surfaceHi
    }
}
