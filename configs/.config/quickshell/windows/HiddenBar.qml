import QtQuick
import Quickshell
import qs.services

// Whether the bar of one monitor is out. Super + B hides it, and then it comes out along
// whichever edge the pointer rests on, top or left, until the pointer leaves it. It lies over
// the windows then, which stay where they are. Over a fullscreen window it steps aside. A panel
// that is open from it always brings it out.
Scope {
    id: root

    required property ShellScreen screen
    // What it goes by:
    property bool fullscreen: false      // a window covers the screen
    property bool panelOnBar: false      // a panel is open that grows out of the bar
    property bool atTop: false           // the pointer is on the top edge
    property bool atLeft: false
    property bool pointerOnBar: false

    readonly property bool reachable: BarMode.hidden && !fullscreen && !Review.on    // the edges bring it out
    readonly property bool shown: panelOnBar || (!fullscreen && (!BarMode.hidden || _peeking))

    // It comes out only when it is wanted, and then lies over the windows, which make no room.
    readonly property bool comesOver: BarMode.hidden || fullscreen

    // How far it has come out from the screen edge, 0 to 1, and how far off that puts it.
    property real out: shown ? 1 : 0
    Behavior on out { NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic } }
    readonly property real offset: -(Theme.barZone + 2) * (1 - out)

    // ── Reaching for it ──
    property bool _peeking: false        // it is out because the pointer reached for it
    property bool _turning: false        // it changes from one edge to the other, out of sight
    // The edge that the pointer is on. In the corner, the layout in use wins.
    readonly property string _edge: {
        if (atTop && atLeft) return BarMode.vertical ? "left" : "top";
        return atTop ? "top" : atLeft ? "left" : "";
    }
    on_EdgeChanged: rest.restart()
    onPointerOnBarChanged: rest.restart()
    Timer {
        id: rest
        interval: root._turning ? 60 : root._edge || root.pointerOnBar ? 120 : 400
        onTriggered: root._look()
    }
    function _look() {
        // A panel that grows out of the bar keeps it where it is. The launcher does not.
        const comes = _edge && !pointerOnBar && !panelOnBar && reachable;
        if (!comes) {
            _turning = false;
            _peeking = reachable && (pointerOnBar || _edge !== "");
            return;
        }
        // From the other edge it goes in first, then turns, then comes out.
        const turn = (_edge === "left") !== BarMode.vertical;
        _turning = turn && out === 0;
        if (turn && out > 0) {
            _peeking = false;
            return;
        }
        BarMode.reachedOn = screen;
        BarMode.reached = _edge;
        if (_turning) rest.restart();
        else _peeking = true;
    }
    // Back in, it returns to the layout that was chosen.
    onOutChanged: {
        if (out > 0 || BarMode.reachedOn !== screen) return;
        BarMode.reached = "";
        if (_edge) rest.restart();
    }
}
