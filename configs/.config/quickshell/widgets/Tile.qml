import QtQuick
import qs.services

// A tile of quick settings: an icon with two lines of text, filled in while it is on.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string detail: ""           // the second line
    property bool on: false
    signal clicked()
    signal rightClicked()

    readonly property color _ink: on ? Theme.ink : Theme.fg

    implicitHeight: 52
    // On: a rounded square. Off: a pill. Pressed: squarer still.
    radius: mouse.pressed ? 10 : on ? 16 : height / 2
    Behavior on radius { Spring {} }
    color: on ? Theme.fill : mouse.containsMouse ? Theme.surfaceHi : Theme.surface
    Behavior on color { ColorAnimation { duration: Theme.time(150) } }

    Txt {
        id: glyph
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        font.pixelSize: 18
        color: root._ink
    }
    Column {
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        Txt {
            width: parent.width
            text: root.label
            font.bold: true
            color: root._ink
        }
        Txt {
            width: parent.width
            visible: text !== ""
            text: root.detail
            font.pixelSize: Theme.fontSmall
            color: root.on ? Theme.ink : Theme.dim
        }
    }
    Ripple {
        id: ripple
        tint: root._ink
    }
    ClickArea {
        id: mouse
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: event => ripple.press(event.x, event.y)
        onClicked: event => event.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }
}
