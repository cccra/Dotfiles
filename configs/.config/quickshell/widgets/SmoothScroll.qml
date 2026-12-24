import QtQuick

// Smooth scrolling for the list or Flickable it is placed in: SmoothScroll { view: list }
// A touchpad moves the content along with the fingers, and lifting them lets it glide on.
// Wheel notches and `scrollTo` ease into place.
WheelHandler {
    id: root

    required property Flickable view
    property real notch: 88              // px for one notch of a wheel
    property real pace: 1.6              // px for one px of the fingers
    // How slowly it moves, in seconds: after this long, about a third of the way is left.
    property real glideTime: 0.2
    property real easeTime: 0.035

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
        view.contentY = _within(view.contentY + distance);
        if (isTouchpad) _trail = [..._trail.slice(-30), { time: Date.now(), distance: distance }];
    }
    function _glide() {
        const now = Date.now();
        const moves = _trail.filter(move => now - move.time < 100);
        _trail = [];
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
