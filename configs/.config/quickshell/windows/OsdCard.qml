import QtQuick
import qs.services
import qs.widgets

// The volume and brightness readout: a pill of its own near the top of the screen.
// The scalloped badge turns with the level. At the end of the range, another press makes
// the slider stretch, and the badge turns a little with it. services/Osd.qml says when it shows.
Rectangle {
    id: root

    property bool shown: false
    readonly property real _level: Math.min(1, Osd.level)

    width: 300
    height: 56
    radius: height / 2
    color: Theme.chip                    // as see-through as the bar, whose glass it has
    border.color: Theme.windowBorder
    border.width: Theme.borderWidth

    readonly property bool present: opacity > 0      // the window is there for as long as this
    visible: present
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.8
    Connections {
        target: Osd
        enabled: root.shown
        // While the pill still fades in, the slider waits, so that the first press is seen too.
        function onPushed(direction: int, held: bool) {
            arriving.direction = direction;
            if (root.opacity === 1) slider.push(direction, held);
            else if (!arriving.running) arriving.start();
        }
    }
    Timer {
        id: arriving
        property int direction: 0
        interval: Theme.time(180)
        onTriggered: slider.push(direction, false)
    }
    Behavior on opacity { NumberAnimation { duration: Theme.time(180) } }
    Behavior on scale { Spring { duration: Theme.time(350); easing.bezierCurve: Theme.springFast } }

    Cookie {
        id: badge
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        height: 40
        color: Osd.muted ? Theme.surfaceHi : Theme.accentSoft
        property real turned: root._level * 200
        Behavior on turned { Spring {} }
        rotation: turned + 5 * slider.pushed
    }
    Txt {
        anchors.centerIn: badge
        text: Osd.icon
        font.pixelSize: 18
        color: Osd.muted ? Theme.dim : Theme.accent
    }
    Slider {
        id: slider
        anchors.left: badge.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        visible: !Osd.isSwitch
        muted: Osd.muted
        value: root._level
    }
    // Do not disturb has its name and state in place of the slider.
    Txt {
        visible: Osd.isSwitch
        anchors.left: badge.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: "Do not disturb"
        font.bold: true
    }
    Txt {
        visible: Osd.isSwitch
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        text: Osd.muted ? "Off" : "On"
        color: Osd.muted ? Theme.fg : Theme.accent
    }
}
