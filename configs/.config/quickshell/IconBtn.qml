import QtQuick

// Glyph button: round, and squarer while pressed or `square`.
Rectangle {
    id: btn

    property string icon: ""
    property int size: Theme.control
    property bool highlight: false
    property bool enabled: true
    property bool square: false
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: mouse.pressed ? size * 0.22 : square ? size * 0.32 : size / 2
    Behavior on radius { NumberAnimation { duration: 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    opacity: enabled ? 1 : 0.35
    color: highlight ? Theme.fill : (mouse.containsMouse ? Theme.surfaceHi : "transparent")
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
        onPressed: e => { if (btn.enabled) ripple.press(e.x, e.y); }
        onClicked: if (btn.enabled) btn.clicked()
    }
}
