import QtQuick
import Quickshell.Widgets
import qs.services

// Press feedback: a wash of colour that spreads from the point pressed. Fills
// its parent; call press(x, y).
ClippingRectangle {
    id: root

    property color tint: Theme.fg

    function press(x: real, y: real) {
        drop.centerX = x;
        drop.centerY = y;
        spread.restart();
    }

    anchors.fill: parent
    radius: parent.radius
    color: "transparent"

    Rectangle {
        id: drop
        property real centerX: 0
        property real centerY: 0
        property real grown: 0           // 0 to 1
        // Across, once it covers the corner that is furthest away.
        readonly property real full: 2 * Math.hypot(Math.max(centerX, root.width - centerX),
                                                    Math.max(centerY, root.height - centerY))
        width: full * grown
        height: width
        radius: width / 2
        x: centerX - width / 2
        y: centerY - height / 2
        color: root.tint
        opacity: 0
    }
    ParallelAnimation {
        id: spread
        NumberAnimation {
            target: drop
            property: "grown"
            from: 0.1
            to: 1
            duration: Theme.time(450)
            easing.type: Easing.OutCubic
        }
        SequentialAnimation {
            PropertyAction { target: drop; property: "opacity"; value: 0.16 }
            PauseAnimation { duration: Theme.time(200) }
            NumberAnimation { target: drop; property: "opacity"; to: 0; duration: Theme.time(300) }
        }
    }
}
