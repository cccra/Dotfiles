import QtQuick
import qs.services

// A slider from 0 to 1: a button with an icon, a track split by an upright handle, and
// the percentage. It does not move by itself: `moved` asks for a new value while the
// handle is dragged, and `value` says where the handle is.
Item {
    id: root

    property real value: 0
    property string icon: ""             // no button without one
    property bool muted: false           // grey instead of amber
    signal moved(value: real)
    signal iconClicked()

    readonly property color _color: muted ? Theme.dim : Theme.accent

    implicitHeight: 32

    IconBtn {
        id: button
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        visible: root.icon !== ""
        icon: root.icon
        onClicked: root.iconClicked()
    }

    Item {
        id: track
        anchors.left: button.visible ? button.right : parent.left
        anchors.leftMargin: button.visible ? 8 : 0
        anchors.right: percentage.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        height: Theme.track

        // The handle glides to a new value, but keeps up with a drag.
        property real shown: Utils.clamp(root.value, 0, 1)
        Behavior on shown {
            enabled: !mouse.pressed
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        readonly property real handleAt: 2 + (width - 4) * shown

        Rectangle {                      // up to the handle
            visible: width > 1
            width: Math.max(0, track.handleAt - 6)
            height: parent.height
            topLeftRadius: height / 2
            bottomLeftRadius: height / 2
            topRightRadius: 2
            bottomRightRadius: 2
            color: root._color
        }
        Rectangle {                      // after it
            visible: width > 1
            x: track.handleAt + 6
            width: Math.max(0, track.width - x)
            height: parent.height
            topLeftRadius: 2
            bottomLeftRadius: 2
            topRightRadius: height / 2
            bottomRightRadius: height / 2
            color: Theme.surfaceHi
        }
        Rectangle {                      // the handle
            x: track.handleAt - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: mouse.pressed ? 2 : 4
            height: Theme.handle + (mouse.pressed ? 4 : 0)
            radius: 2
            color: root._color
            Behavior on width { NumberAnimation { duration: 120 } }
            Behavior on height { NumberAnimation { duration: 120 } }
        }

        // Reaches a little past the track, so that it is easy to hit.
        MouseArea {
            id: mouse
            readonly property int beside: 8
            anchors.fill: parent
            anchors.leftMargin: -beside
            anchors.rightMargin: -beside
            anchors.topMargin: -12
            anchors.bottomMargin: -12
            cursorShape: Qt.PointingHandCursor

            function moveTo(x: real) {
                root.moved(Utils.clamp((x - beside) / track.width, 0, 1));
            }
            onPressed: event => moveTo(event.x)
            onPositionChanged: event => { if (pressed) moveTo(event.x); }

            WheelNotches { id: notches }
            onWheel: event => {
                const steps = notches.take(event);
                if (steps) root.moved(Utils.clamp(root.value + steps * 0.05, 0, 1));
            }
        }
    }

    Txt {
        id: percentage
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.value * 100) + "%"
        color: Theme.dim
    }
}
