import QtQuick

// Counts turns of a wheel up to whole notches. Touchpads and fine wheels send many
// small steps, and sideways ones that count for nothing.
QtObject {
    property real swipe: 1               // what a touchpad's steps count for: at 1, a notch is 10 px of a swipe
    property real turned: 0

    // The notches completed by one more wheel event: above 0 is up, below 0 is down.
    function take(e: var): int {
        turned += e.angleDelta.y * (e.phase === Qt.NoScrollPhase ? 1 : swipe);
        const whole = Math.trunc(turned / 120);
        turned -= whole * 120;
        return whole;
    }
}
