import QtQuick
import qs.services

// Glyph button: round, and squarer while pressed or `square`.
Rectangle {
    id: btn

    property string icon: ""
    property int size: Theme.buttonSize
    property bool highlight: false
    property bool square: false
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: mouse.pressed ? size * 0.22 : square ? size * 0.32 : size / 2
    Behavior on radius { NumberAnimation { duration: 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    opacity: enabled ? 1 : 0.35
    color: highlight ? Theme.fill : Qt.alpha(Theme.surfaceHi, enabled && mouse.containsMouse ? 1 : 0)
    Behavior on color { ColorAnimation { duration: 120 } }

    Txt {
        anchors.centerIn: parent
        text: btn.icon
        font.pixelSize: btn.size * 0.5
        color: btn.highlight ? Theme.ink : Theme.fg
    }
    Ripple { id: ripple; tint: btn.highlight ? Theme.ink : Theme.fg }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: e => ripple.press(e.x, e.y)
        onClicked: btn.clicked()
    }
}
