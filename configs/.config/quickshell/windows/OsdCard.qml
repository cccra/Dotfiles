import QtQuick
import qs.services
import qs.widgets

// The volume and brightness readout: a pill of its own near the top of the screen.
// The scalloped badge turns with the level.
Rectangle {
    id: root

    readonly property real level: Math.min(1, Levels.value)
    readonly property bool quiet: Levels.isVolume && Levels.muted
    property bool shown: false

    width: 300
    height: 56
    radius: height / 2
    color: Theme.bg
    border.color: Theme.windowBorder
    border.width: Theme.borderWidth

    visible: opacity > 0
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.8
    Behavior on opacity { NumberAnimation { duration: 180 } }
    Behavior on scale {
        NumberAnimation { duration: 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springFast }
    }

    Cookie {
        id: badge
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        height: 40
        color: root.quiet ? Theme.surfaceHi : Theme.accentSoft
        rotation: root.level * 200
        Behavior on rotation { NumberAnimation { duration: 400; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    }
    Txt {
        anchors.centerIn: badge
        text: Levels.icon
        font.pixelSize: 18
        color: root.quiet ? Theme.dim : Theme.accent
    }
    Slider {
        anchors.left: badge.right
        anchors.right: parent.right
        anchors.leftMargin: 12
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        muted: root.quiet
        value: root.level
    }
}
