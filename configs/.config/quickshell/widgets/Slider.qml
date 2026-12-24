import QtQuick
import qs.services

// Material slider: a track split by an upright handle, with an icon button
// before it and a percentage after. `value` is 0..1; `moved` fires while dragging.
Item {
    id: s

    property real value: 0
    property string icon: ""
    property color fill: Theme.accent
    property bool muted: false
    property bool showLabel: true
    signal moved(real v)
    signal iconClicked()

    implicitHeight: 32

    IconBtn {
        id: iconBtn
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        icon: s.icon
        visible: s.icon !== ""
        onClicked: s.iconClicked()
    }

    Item {
        id: track
        anchors.left: iconBtn.visible ? iconBtn.right : parent.left
        anchors.leftMargin: iconBtn.visible ? 8 : 0
        anchors.right: label.visible ? label.left : parent.right
        anchors.rightMargin: label.visible ? 8 : 0
        anchors.verticalCenter: parent.verticalCenter
        height: Theme.track

        property real shown: Math.min(1, Math.max(0, s.value))
        Behavior on shown { enabled: !drag.pressed; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        readonly property real at: 2 + (width - 4) * shown

        Rectangle {
            visible: width > 1
            width: Math.max(0, track.at - 6)
            height: parent.height
            topLeftRadius: height / 2
            bottomLeftRadius: height / 2
            topRightRadius: 2
            bottomRightRadius: 2
            color: s.muted ? Theme.dim : s.fill
        }
        Rectangle {
            visible: width > 1
            x: track.at + 6
            width: Math.max(0, track.width - x)
            height: parent.height
            topLeftRadius: 2
            bottomLeftRadius: 2
            topRightRadius: height / 2
            bottomRightRadius: height / 2
            color: Theme.surfaceHi
        }
        Rectangle {
            x: track.at - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: drag.pressed ? 2 : 4
            height: Theme.handle + (drag.pressed ? 4 : 0)
            radius: 2
            color: s.muted ? Theme.dim : s.fill
            Behavior on width { NumberAnimation { duration: 120 } }
            Behavior on height { NumberAnimation { duration: 120 } }
        }

        MouseArea {
            id: drag
            anchors.fill: parent
            anchors.margins: -8
            anchors.topMargin: -12
            anchors.bottomMargin: -12
            cursorShape: Qt.PointingHandCursor
            function update(x) { s.moved(Math.min(1, Math.max(0, (x - 8) / track.width))); }
            onPressed: e => update(e.x)
            onPositionChanged: e => { if (pressed) update(e.x); }
            WheelNotches { id: notches }
            onWheel: e => {
                const turned = notches.take(e);
                if (turned) s.moved(Math.min(1, Math.max(0, s.value + turned * 0.05)));
            }
        }
    }

    Txt {
        id: label
        visible: s.showLabel
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        horizontalAlignment: Text.AlignRight
        color: Theme.dim
        text: Math.round(s.value * 100) + "%"
    }
}
