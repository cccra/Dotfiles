import QtQuick

// Smooth scrolling for the Flickable it is placed in. A touchpad moves the content along
// with the fingers, and lifting them lets it glide on. Wheel notches and `to` ease into place.
WheelHandler {
    id: root

    required property Flickable view
    property real notch: 88              // px for one notch of a wheel
    property real pace: 1.6              // px for one px of the fingers
    // Time constants, s: after one of them, about a third of the distance is left.
    property real glide: 0.2
    property real ease: 0.035

    property real goal: 0
    property bool coasting: false        // on the speed of the fingers
    property var trail: []               // the last moves of the fingers, { t: ms, dy: px }
    // Where the content is headed, for moves that add up.
    readonly property real aim: drive.running && !coasting ? goal : view.contentY

    function clamp(y: real): real {
        return Math.max(view.originY, Math.min(y, view.originY + view.contentHeight - view.height));
    }
    // Ease to `y`, from no further away than `reach`.
    function to(y: real, reach: real) {
        goal = clamp(y);
        coasting = false;
        const from = Math.max(goal - reach, Math.min(view.contentY, goal + reach));
        if (from !== view.contentY) view.contentY = from;
        drive.restart();
    }
    function stop() {
        drive.stop();
        coasting = false;
    }
    // Stop, at the goal if there is one.
    function settle() {
        const y = aim;
        stop();
        if (y !== view.contentY) view.contentY = y;
    }
    function coast() {
        const now = Date.now(), moves = trail.filter(m => now - m.t < 100);
        trail = [];
        if (moves.length < 2) return;
        // The first move came before its own time stamp. Fingers that rest before they lift slow it down.
        const speed = moves.slice(1).reduce((sum, m) => sum + m.dy, 0) / Math.max(16, now - moves[0].t) * 1000;
        if (Math.abs(speed) < 50) return;
        goal = Math.round(view.contentY + speed * glide);
        coasting = true;
        drive.restart();
    }

    target: null
    acceptedDevices: PointerDevice.AllDevices
    onWheel: e => {
        if (e.phase === Qt.ScrollEnd) return coast();
        if (e.phase === Qt.NoScrollPhase && e.pixelDelta.y === 0) return to(aim - e.angleDelta.y / 120 * notch, Infinity);
        const dy = -e.pixelDelta.y * pace;
        stop();
        view.contentY = clamp(view.contentY + dy);
        if (e.phase !== Qt.NoScrollPhase) trail = [...trail.slice(-30), { t: Date.now(), dy: dy }];
    }

    // The distance left shrinks by the same share in equal times, so a glide sets off at
    // the speed of the fingers: distance / time constant.
    readonly property FrameAnimation drive: FrameAnimation {
        onTriggered: {
            const left = (root.goal - root.view.contentY) * Math.exp(-Math.min(frameTime, 0.05) / (root.coasting ? root.glide : root.ease));
            const y = root.goal - left, within = root.clamp(y);
            const done = Math.abs(left) < 0.5 || within !== y;
            root.view.contentY = done ? root.clamp(root.goal) : y;
            if (done) root.stop();
        }
    }
    // Dragging takes over.
    readonly property Connections drag: Connections {
        target: root.view
        function onMovementStarted() { root.stop(); }
    }
}
