import QtQuick
import qs.services

// Smooth scrolling for the list or Flickable it is placed in: SmoothScroll { view: list }
// A touchpad moves the content along with the fingers, and lifting them lets it glide on.
// At the first and the last line the content gives a little, and settles back.
// Wheel notches and `scrollTo` ease into place.
WheelHandler {
    id: root

    required property Flickable view
    property real notch: 88              // px for one notch of a wheel
    property real pace: 1.6              // px for one px of the fingers
    // How slowly it moves, in seconds: after this long, about a third of the way is left.
    property real glideTime: 0.2
    property real easeTime: 0.035
    property real give: 0.25             // how far the ends follow the fingers, at first: 1 is all the way

    // Where the content is headed, for moves that add up.
    readonly property real aim: _moving.running && !_gliding ? _goal : view.contentY

    property real _goal: 0
    property bool _gliding: false        // on the speed of the fingers
    property var _trail: []              // the last moves of the fingers: [{ time, distance }], in ms and px

    // Ease to `y`, from no further away than `reach`.
    function scrollTo(y: real, reach: real) {
        _goal = _within(y);
        _gliding = false;
        const from = Math.max(_goal - reach, Math.min(view.contentY, _goal + reach));
        if (from !== view.contentY) view.contentY = from;
        _moving.restart();
    }
    function stop() {
        _moving.stop();
        _gliding = false;
    }
    // Stop, at the goal if there is one.
    function settle() {
        const y = aim;
        stop();
        if (y !== view.contentY) view.contentY = y;
    }

    // The nearest place that does not go past the first or the last line.
    function _within(y: real): real {
        return Math.max(view.originY, Math.min(y, view.originY + view.contentHeight - view.height));
    }

    // ── Past the ends ──
    // The content itself stops there, and is only drawn further along: a Flickable puts back
    // at once what is out of bounds. Only a list that scrolls gives, and none does while
    // animations are off.
    property real _past: 0               // px beyond the last line, or below 0 before the first
    property real _pastSpeed: 0          // px/s
    readonly property bool _gives: view.contentHeight > view.height && view.height > 0 && Theme.time(1000) > 0
    readonly property Translate _shift: Translate { y: -root._past }
    Component.onCompleted: view.contentItem.transform = [_shift]

    // How far past the end is drawn for fingers that have gone `y` past it: less and less, and
    // never a whole view. `_asked` is the way back.
    function _stretched(y: real): real {
        return _gives ? Math.sign(y) * view.height * (1 - 1 / (Math.abs(y) * give / view.height + 1)) : 0;
    }
    function _asked(past: real): real {
        if (!past || !_gives) return 0;
        return Math.sign(past) * view.height / give * (1 / (1 - Math.min(0.9, Math.abs(past) / view.height)) - 1);
    }
    // Back to the end, or first a little past it for content that arrives at some speed.
    function _settle(speed: real) {
        _pastSpeed = Utils.clamp(speed, -1500, 1500);
        _settling.restart();
    }
    readonly property FrameAnimation _settling: FrameAnimation {
        onTriggered: {
            const time = Math.min(frameTime, 0.034) * 1000 / Theme.time(1000);
            const [past, speed] = root._gives ? Utils.spring(root._past, root._pastSpeed, 0, 16, 1, time) : [0, 0];
            const there = Math.abs(past) < 0.5 && Math.abs(speed) < 20;
            root._past = there ? 0 : past;
            root._pastSpeed = speed;
            if (there) stop();
        }
    }
    // In case nobody says that the fingers have lifted, such as when the pointer has left.
    readonly property Timer _resting: Timer {
        interval: 400
        onTriggered: if (root._past) root._settle(0)
    }

    target: null
    acceptedDevices: PointerDevice.AllDevices
    onWheel: event => {
        // The fingers lift off the touchpad.
        if (event.phase === Qt.ScrollEnd) return _glide();
        // The notch of a wheel.
        const isTouchpad = event.phase !== Qt.NoScrollPhase;
        if (!isTouchpad && event.pixelDelta.y === 0)
            return scrollTo(aim - event.angleDelta.y / 120 * notch, Infinity);
        // The fingers move.
        const distance = -event.pixelDelta.y * pace;
        stop();
        if (!isTouchpad) {
            view.contentY = _within(view.contentY + distance);
            return;
        }
        _settling.stop();
        const y = view.contentY + _asked(_past) + distance;
        view.contentY = _within(y);
        _past = _stretched(y - view.contentY);
        _resting.restart();
        _trail = [..._trail.slice(-30), { time: Date.now(), distance: distance }];
    }
    function _glide() {
        const now = Date.now();
        const moves = _trail.filter(move => now - move.time < 100);
        _trail = [];
        _resting.stop();
        if (_past) return _settle(0);
        if (moves.length < 2) return;
        // The first move came before its own time stamp. Fingers that rest before they
        // lift slow it down.
        const distance = moves.slice(1).reduce((sum, move) => sum + move.distance, 0);
        const speed = distance / Math.max(16, now - moves[0].time) * 1000;       // px/s
        if (Math.abs(speed) < 50) return;
        _goal = Math.round(view.contentY + speed * glideTime);
        _gliding = true;
        _moving.restart();
    }

    // Runs at every frame of a movement. What is left of the way shrinks by the same share
    // in equal times, so a glide sets off at the speed of the fingers.
    readonly property FrameAnimation _moving: FrameAnimation {
        onTriggered: {
            const time = root._gliding ? root.glideTime : root.easeTime;
            const left = (root._goal - root.view.contentY) * Math.exp(-Math.min(frameTime, 0.05) / time);
            const y = root._goal - left;
            if (root._gliding && root._within(y) !== y) root._settle(left / time);     // some speed is left
            const done = Math.abs(left) < 0.5 || root._within(y) !== y;
            root.view.contentY = done ? root._within(root._goal) : y;
            if (done) root.stop();
        }
    }
    // Dragging the content takes over.
    readonly property Connections _dragging: Connections {
        target: root.view
        function onMovementStarted() { root.stop(); }
    }
}
