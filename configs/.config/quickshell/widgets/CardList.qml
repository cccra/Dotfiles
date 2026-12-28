import QtQuick
import qs.services

// A list of cards that closes up smoothly: one that goes fades away while the others slide
// into its place, and they make room for a new one, which fades in.
ListView {
    id: root

    readonly property int slideTime: Theme.time(350)     // as long as the card around it takes to resize

    component Slide: NumberAnimation {
        property: "y"
        duration: root.slideTime
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0, 0, 1, 1, 1]
    }

    boundsBehavior: Flickable.StopAtBounds
    // Cards differ in height, and the list only knows that of those that it has made.
    cacheBuffer: 20000

    // Cards call this when their height changes. While cards fade in or slide, the list
    // misses that and would keep room for the old height, so lay it out again: at once, and
    // when they have come to rest, as those that slide keep to where they were sent.
    function fit() {
        Qt.callLater(_layOut);
        atRest.restart();
    }
    Timer {
        id: atRest
        interval: root.slideTime + 50
        onTriggered: root._layOut()
    }
    // forceLayout() does nothing unless cards came or went, but a change to this margin does.
    function _layOut() {
        displayMarginEnd = displayMarginEnd ? 0 : 1;
    }

    add: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.time(250) }
    }
    remove: Transition {
        SequentialAnimation {
            PropertyAction { property: "enabled"; value: false }     // no more clicks
            PropertyAction { property: "z"; value: -1 }              // the others pass over it
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.time(180) }
        }
    }
    move: Transition { Slide {} }
    displaced: Transition {
        Slide {}
        // One that was still fading in.
        NumberAnimation { property: "opacity"; to: 1; duration: Theme.time(250) }
    }
}
