import QtQuick
import Quickshell
import Quickshell.Io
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
    property bool dragging: false        // a slider, which goes on wherever the pointer is
    property bool settled: true          // the bar is laid out along the edge in use
    property var moves: null             // changes with each move of the pointer on the bar or an edge

    readonly property bool reachable: BarMode.hidden && !fullscreen && !Review.on    // the edges bring it out
    readonly property bool shown: panelOnBar || (!fullscreen && (!BarMode.hidden || _peeking))

    // It comes out only when it is wanted, and then lies over the windows, which make no room.
    readonly property bool comesOver: BarMode.hidden || fullscreen

    // How far it has come out from the screen edge, 0 to 1, and how far off that puts it.
    property real out: shown ? 1 : 0
    Behavior on out { NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic } }
    onShownChanged: if (comesOver) Tweaks.barSlides(Theme.time(200) + 100)
    readonly property real offset: -(Theme.barZone + 2) * (1 - out)

    // ── Reaching for it ──
    property bool _peeking: false        // it is out because the pointer reached for it
    property bool _turning: false        // it changes from one edge to the other, out of sight
    onSettledChanged: if (_turning) rest.restart()
    // The edge that the pointer is on. In the corner, the layout in use wins.
    readonly property string _edge: {
        if (_gone) return "";
        if (atTop && atLeft) return BarMode.vertical ? "left" : "top";
        return atTop ? "top" : atLeft ? "left" : "";
    }
    readonly property bool _onBar: pointerOnBar && !_gone
    on_EdgeChanged: rest.restart()
    on_OnBarChanged: rest.restart()
    Timer {
        id: rest
        interval: root._turning ? 40 : root._edge || root._onBar ? 120 : 400
        onTriggered: root._look()
    }
    function _look() {
        // A panel that grows out of the bar keeps it where it is. The launcher does not.
        const comes = _edge && !_onBar && !panelOnBar && reachable;
        if (!comes) {
            _turning = false;
            _peeking = reachable && (_onBar || _edge !== "");
            _turnBack();
            return;
        }
        // From the other edge it goes in first, then turns, and comes out once all of it is in place.
        const turn = (_edge === "left") !== BarMode.vertical;
        if (turn && out > 0) {
            _peeking = false;
            return;
        }
        if (turn) _turning = true;
        BarMode.reachedOn = screen;
        BarMode.reached = _edge;
        if (turn) rest.restart();
        if (turn || _turning && !settled) return;
        _turning = false;
        _peeking = true;
    }
    // Back in, it returns to the layout that was chosen.
    function _turnBack() {
        if (shown || out > 0 || BarMode.reachedOn !== screen) return;
        BarMode.reached = "";
    }
    onOutChanged: {
        if (out > 0) return;
        _turnBack();
        if (_edge) rest.restart();
    }

    // ── Whether the pointer is really there ──
    // Now and then a window is not told that the pointer has left it, and the bar would stay out.
    // So while the pointer seems to rest on the bar, this asks Hyprland where it is.
    property bool _gone: false           // it left without a word
    onMovesChanged: _heard()
    onAtTopChanged: _heard()
    onAtLeftChanged: _heard()
    onPointerOnBarChanged: _heard()
    function _heard() {
        _gone = false;
        if (asking.running) asking.restart();
    }
    Timer {
        id: asking
        interval: 1000
        repeat: true
        running: root._peeking && !root.panelOnBar && !root.dragging && (root._onBar || root._edge !== "")
        onTriggered: place.running = true
    }
    Process {
        id: place
        command: ["hyprctl", "-j", "cursorpos"]
        stdout: StdioCollector {
            onStreamFinished: {
                const at = Utils.parseJson(text);
                if (!asking.running || !root.screen || isNaN(at.x) || isNaN(at.y)) return;
                const away = BarMode.vertical ? at.x - root.screen.x : at.y - root.screen.y;
                const along = BarMode.vertical ? at.y - root.screen.y : at.x - root.screen.x;
                const length = BarMode.vertical ? root.screen.height : root.screen.width;
                root._gone = away < 0 || away > Theme.barZone + 1 || along < 0 || along > length;
            }
        }
    }
}
