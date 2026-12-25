import QtQuick
import qs.services

// A button with a word on it.
Rectangle {
    id: root

    property string label: ""
    property bool highlight: false       // filled with amber
    signal clicked()

    readonly property color _ink: highlight ? Theme.ink : Theme.fg

    implicitWidth: word.implicitWidth + 32
    implicitHeight: 36
    radius: mouse.pressed ? 10 : height / 2
    Behavior on radius { Spring { duration: Theme.time(350) } }
    color: highlight ? Theme.fill : mouse.containsMouse ? Theme.surfaceHi : Theme.surface
    Behavior on color { ColorAnimation { duration: Theme.time(120) } }

    Txt {
        id: word
        anchors.centerIn: parent
        text: root.label
        font.bold: true
        color: root._ink
    }
    Ripple {
        id: ripple
        tint: root._ink
    }
    ClickArea {
        id: mouse
        onPressed: event => ripple.press(event.x, event.y)
        onClicked: root.clicked()
    }
}
