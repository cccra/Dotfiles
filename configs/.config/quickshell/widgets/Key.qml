import QtQuick
import qs.services

// A key of the keyboard, as it is shown in lists of them.
Rectangle {
    id: root

    property string text: ""
    property color textColor: Theme.fg

    width: Math.max(height, label.implicitWidth + 10)
    height: 18
    radius: 5
    color: Theme.surfaceHi
    Txt {
        id: label
        anchors.centerIn: parent
        text: root.text
        font.pixelSize: Theme.fontSmall
        color: root.textColor
    }
}
