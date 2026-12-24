import QtQuick
import Quickshell.Widgets
import qs.services

// Press feedback: a wash of colour that spreads from the point pressed. Fills
// its parent; call press(x, y).
ClippingRectangle {
    id: root

    property color tint: Theme.fg
    anchors.fill: parent
    radius: parent.radius
    color: "transparent"

    function press(x: real, y: real) {
        drop.cx = x;
        drop.cy = y;
        spread.restart();
    }
    Rectangle {
        id: drop
        property real cx: 0
        property real cy: 0
        readonly property real reach: 2 * Math.hypot(Math.max(cx, root.width - cx), Math.max(cy, root.height - cy))
        property real grown: 0
        width: reach * grown
        height: width
        radius: width / 2
        x: cx - width / 2
        y: cy - height / 2
        color: root.tint
        opacity: 0
    }
    ParallelAnimation {
        id: spread
        NumberAnimation { target: drop; property: "grown"; from: 0.1; to: 1; duration: 450; easing.type: Easing.OutCubic }
        SequentialAnimation {
            NumberAnimation { target: drop; property: "opacity"; from: 0.16; to: 0.16; duration: 200 }
            NumberAnimation { target: drop; property: "opacity"; to: 0; duration: 300 }
        }
    }
}
