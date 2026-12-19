import QtQuick

// Round glyph button.
Rectangle {
    id: btn

    property string icon: ""
    property int size: 30
    property bool highlight: false
    property bool enabled: true
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    opacity: enabled ? 1 : 0.35
    color: highlight ? Theme.accent : (mouse.containsMouse ? Theme.surfaceHi : "transparent")
    Behavior on color { ColorAnimation { duration: 120 } }

    Txt {
        anchors.centerIn: parent
        text: btn.icon
        font.pixelSize: btn.size * 0.5
        color: btn.highlight ? Theme.ink : Theme.fg
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (btn.enabled) btn.clicked()
    }
}
