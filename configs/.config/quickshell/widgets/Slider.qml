import QtQuick
import qs.services

// A slider from 0 to 1: a thick track split by an upright handle, with an icon in its far
// end, and a reading. It does not move by itself: `moved` asks for a new value while the
// handle is dragged, and `value` says where the handle is. push() shows that it is at its end.
Item {
    id: root

    property real value: 0
    property string icon: ""             // none without one
    property bool iconActs: false        // a tap on the icon is `iconClicked`, and does not move the handle
    property bool muted: false           // grey instead of amber
    property string reading: Math.round(value * 100) + "%"       // at its end
    property int thickness: Theme.slider
    property bool wheel: true            // the wheel moves it. Without this, what it is in scrolls
    property real notch: 0.05            // what a notch of the wheel adds
    property bool stepped: false         // it takes only some values, and glides between them in a drag too
    signal moved(value: real)
    signal iconClicked()
    readonly property alias held: mouse.pressed          // the pointer has hold of it

    // Asked to go up (1) or down (-1) from where it can't.
    function push(direction: int, held: bool) { give.push(direction, held); }
    readonly property alias pushed: give.amount       // how far that has it stretched, from -1 to 1

    readonly property color _fill: muted ? Theme.dim : Theme.fill
    readonly property int _handle: thickness + 8         // its height
    readonly property real _radius: Math.min(Theme.sliderRadius, thickness / 2)

    implicitHeight: _handle

    Item {
        id: track
        anchors.left: parent.left
        anchors.right: number.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        height: root.thickness
        transform: Stretch { id: give; item: track }

        // The handle glides to a new value, but keeps up with a drag.
        property real shown: Utils.clamp(root.value, 0, 1)
        Behavior on shown {
            enabled: !mouse.pressed || root.stepped
            NumberAnimation { duration: Theme.time(180); easing.type: Easing.OutCubic }
        }
        readonly property real handleAt: 2 + (width - 4) * shown
        readonly property int gap: 6     // from the middle of the handle to either part

        Rectangle {                      // up to the handle
            visible: width > 1
            width: Math.max(0, track.handleAt - track.gap)
            height: parent.height
            topLeftRadius: root._radius
            bottomLeftRadius: root._radius
            topRightRadius: 2
            bottomRightRadius: 2
            color: root._fill
        }
        Rectangle {                      // after it
            visible: width > 1
            x: track.handleAt + track.gap
            width: Math.max(0, track.width - x)
            height: parent.height
            topLeftRadius: 2
            bottomLeftRadius: 2
            topRightRadius: root._radius
            bottomRightRadius: root._radius
            color: Theme.accentTrack
        }
        Rectangle {                      // the handle
            x: track.handleAt - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: mouse.pressed ? 2 : 4
            height: root._handle
            radius: width / 2
            color: root._fill
            Behavior on width { NumberAnimation { duration: Theme.time(120) } }
        }

        // The icon rests at the far end. When the handle gets there it hops onto the
        // filled part, and rides along.
        Txt {
            id: glyph
            readonly property int reach: 15      // from the end of a part to the middle of the icon
            readonly property real rest: track.width - reach
            readonly property real middle: hopped ? track.handleAt - track.gap - reach : rest
            readonly property bool passed: track.handleAt + track.gap > rest - reach
            property bool hopped: false
            Component.onCompleted: hopped = passed
            onPassedChanged: hop.restart()
            SequentialAnimation {
                id: hop
                NumberAnimation { target: glyph; property: "opacity"; to: 0; duration: Theme.time(60) }
                ScriptAction { script: glyph.hopped = glyph.passed }
                NumberAnimation { target: glyph; property: "opacity"; to: 1; duration: Theme.time(90) }
            }
            visible: root.icon !== ""
            x: middle - width / 2
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.pixelSize: 16
            color: hopped ? Theme.ink : root.muted ? Theme.fg : Theme.accent
        }

        // As tall as the handle, and a little longer than the track, so that the ends are
        // easy to hit.
        MouseArea {
            id: mouse
            readonly property int beside: 8
            property real tappedAt: -1   // where the icon was pressed, until that becomes a drag
            anchors.fill: parent
            anchors.leftMargin: -beside
            anchors.rightMargin: -beside
            anchors.topMargin: (root.thickness - root._handle) / 2
            anchors.bottomMargin: anchors.topMargin
            cursorShape: Qt.PointingHandCursor

            function moveTo(x: real) {
                root.moved(Utils.clamp((x - beside) / track.width, 0, 1));
            }
            onPressed: event => {
                const onIcon = root.iconActs && glyph.visible && Math.abs(event.x - beside - glyph.middle) <= glyph.reach;
                tappedAt = onIcon ? event.x : -1;
                if (!onIcon) moveTo(event.x);
            }
            onPositionChanged: event => {
                if (!pressed || (tappedAt >= 0 && Math.abs(event.x - tappedAt) < 5)) return;
                tappedAt = -1;
                moveTo(event.x);
            }
            onReleased: if (tappedAt >= 0) root.iconClicked()

            WheelNotches { id: notches }
            onWheel: event => {
                event.accepted = root.wheel;
                if (!root.wheel) return;
                const steps = notches.take(event);
                if (!steps) return;
                if (steps > 0 ? root.value >= 1 : root.value <= 0) root.push(steps, true);
                else root.moved(Utils.clamp(root.value + steps * root.notch, 0, 1));
            }
        }
    }

    Txt {
        id: number
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        horizontalAlignment: Text.AlignRight
        text: root.reading
        color: Theme.dim
    }
}
