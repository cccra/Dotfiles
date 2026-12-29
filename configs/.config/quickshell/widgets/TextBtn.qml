import QtQuick
import qs.services

// A button with a word on it. A small one goes on or under a notification, where only its
// colour tells it apart from the text.
Rectangle {
    id: root

    property string label: ""
    property bool highlight: false       // filled with amber
    property bool small: false
    signal clicked()

    readonly property bool _filled: highlight || (small && mouse.containsMouse)
    readonly property color _ink: _filled ? Theme.ink : Theme.fg

    implicitWidth: word.implicitWidth + (small ? 20 : 32)
    implicitHeight: small ? 22 : 36
    radius: mouse.pressed ? height * 0.28 : height / 2
    Behavior on radius { Spring { duration: Theme.time(350) } }
    color: {
        if (_filled) return Theme.fill;
        if (small) return Theme.accentSoft;
        return mouse.containsMouse ? Theme.surfaceHi : Theme.surface;
    }
    Behavior on color { ColorAnimation { duration: Theme.time(120) } }

    Txt {
        id: word
        anchors.centerIn: parent
        width: Math.min(implicitWidth, parent.width - 16)
        text: root.label
        textFormat: Text.PlainText
        font.bold: !root.small
        font.pixelSize: root.small ? Theme.fontSmall : Theme.fontSize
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
