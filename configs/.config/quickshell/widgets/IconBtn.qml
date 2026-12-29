import QtQuick
import qs.services

// A button with an icon: round, and squarer while pressed or `square`.
Rectangle {
    id: root

    property string icon: ""
    property int size: Theme.buttonSize
    property bool highlight: false       // filled with amber
    property bool square: false
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: mouse.pressed ? size * 0.22 : square ? size * 0.32 : size / 2
    Behavior on radius { Spring { duration: Theme.time(350) } }
    opacity: enabled ? 1 : 0.35
    color: highlight ? Theme.fill : Qt.alpha(Theme.fg, enabled && mouse.containsMouse ? 0.12 : 0)      // shows on any card
    Behavior on color { ColorAnimation { duration: Theme.time(120) } }

    Txt {
        anchors.centerIn: parent
        text: root.icon
        font.pixelSize: root.size * 0.5
        color: root.highlight ? Theme.ink : Theme.fg
    }
    Ripple {
        id: ripple
        tint: root.highlight ? Theme.ink : Theme.fg
    }
    ClickArea {
        id: mouse
        onPressed: event => ripple.press(event.x, event.y)
        onClicked: root.clicked()
    }
}
