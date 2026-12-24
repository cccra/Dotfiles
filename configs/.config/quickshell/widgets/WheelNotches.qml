import QtQuick

// Counts turns of a wheel up to whole notches. Touchpads and fine wheels send many
// small steps, and sideways ones that count for nothing. For use where a wheel turns:
//     WheelNotches { id: notches }
//     onWheel: event => { const steps = notches.take(event); … }
QtObject {
    id: root

    property real swipe: 1               // what a touchpad's steps count for: at 1, a notch is 10 px of a swipe
    property real _turned: 0

    // The notches completed by one more wheel event: above 0 is up, below 0 is down.
    function take(event: var): int {
        _turned += event.angleDelta.y * (event.phase === Qt.NoScrollPhase ? 1 : swipe);
        const whole = Math.trunc(_turned / 120);
        _turned -= whole * 120;
        return whole;
    }
}
