import QtQuick
import qs.services
import qs.widgets
import qs.bar

// Handles the pointer on a slider that is out on the bar. A drag ends when the pointer
// leaves the window it started in, so this lies in the large window: a drag can go on
// anywhere on the monitor.
MouseArea {
    id: root

    required property Bar bar

    // The slider it lies on: the one that is out, or the one being dragged until it is let go.
    property BarSlider slider: null
    readonly property BarSlider _out: bar.slider
    on_OutChanged: if (!pressed) _take()
    function _take() {
        if (slider) slider.over = slider.held = false;
        slider = _out;
        if (slider) slider.over = containsMouse;
    }

    readonly property real _start: slider ? slider.trackStart : 0
    readonly property real _length: slider ? slider.trackLength : 0
    visible: slider !== null
    x: BarMode.vertical ? 0 : _start
    y: BarMode.vertical ? _start : 0
    width: BarMode.vertical ? Theme.barZone : _length
    height: BarMode.vertical ? _length : Theme.barZone

    hoverEnabled: true
    preventStealing: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    // A press on the icon's own place is a click, unless the pointer moves.
    property real _tapped: -1            // where it was pressed, or -1 once it is a drag
    function _along(event: var): real {
        return BarMode.vertical ? event.y : event.x;
    }
    function _follow(event: var) {
        const at = _along(event);
        if (_tapped >= 0 && Math.abs(at - _tapped) < 4) return;
        _tapped = -1;
        slider.moveTo(_start + at);
    }

    onContainsMouseChanged: if (slider) slider.over = containsMouse
    onPressedChanged: {
        if (slider) slider.held = pressed && pressedButtons === Qt.LeftButton;
        if (!pressed && slider !== _out) _take();
    }
    onPressed: event => {
        if (event.button !== Qt.LeftButton) return;
        const at = _along(event);
        _tapped = at >= slider.iconStart ? at : -1;
        _follow(event);
    }
    onPositionChanged: event => { if (event.buttons & Qt.LeftButton) _follow(event); }
    onClicked: event => {
        if (event.button === Qt.RightButton) slider.rightClicked();
        else if (event.button === Qt.MiddleButton) slider.middleClicked();
        else if (_tapped >= 0) slider.clicked();
    }
    WheelNotches { id: notches }
    onWheel: event => {
        const steps = notches.take(event);
        if (steps) slider.scrolled(steps);
    }
}
