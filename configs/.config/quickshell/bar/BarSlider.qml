import QtQuick
import qs.services
import qs.widgets

// A bar item for a level. Resting the pointer on it grows a small slider out of the
// icon, which stays where it is. While the bar is tight, the number shows only beside the
// slider.
//
// The pointer on the slider is not handled here but in windows/SliderGrip.qml, which
// sets `over` and `held` and calls moveTo().
BarStrip {
    id: root

    required property BarChip chip       // the one it is in
    property string kind: ""             // "volume" or "brightness", as in Osd
    property real value: 0               // 0 to 1
    property bool muted: false
    property alias icon: item.icon
    property alias color: item.color

    signal moved(value: real)
    signal clicked()
    signal rightClicked()
    signal middleClicked()
    signal scrolled(steps: int)

    readonly property real _level: Utils.clamp(value, 0, 1)
    readonly property string _percent: Math.round(value * 100)

    // ── When it is out: after a moment, and for as long as it is dragged ──
    property bool over: false            // the pointer is on the slider
    property bool held: false            // and drags it
    readonly property bool open: slider.open

    readonly property real _start: chip.start + (BarMode.vertical ? parent.y + y : parent.x + x)
    readonly property real _pointer: chip.bar.pointer
    readonly property bool _hovered: _pointer >= _start && _pointer < _start + (BarMode.vertical ? height : width)
    readonly property bool _wanted: _hovered || over || held
    property bool _rested: false         // the same, a moment later
    on_WantedChanged: wait.restart()
    Timer {
        id: wait
        interval: root._wanted ? 250 : 200
        onTriggered: root._rested = root._wanted
    }

    // ── Where it is, along the bar ──
    readonly property real trackStart: chip.start
        + (BarMode.vertical ? parent.y + y + slider.height : parent.x + x + slider.width) - track.out
    readonly property alias trackLength: track.length
    readonly property real iconStart: track.out          // from trackStart to where the icon rests
    // How much longer it is about to get. Below 0 while the slider goes back in.
    readonly property real pending: slider.open ? slider.fullSize - slider.size : -slider.size
    readonly property alias out: slider.size
    readonly property alias most: slider.fullSize

    // Set the level to this place along the bar.
    function moveTo(along: real) {
        const part = Utils.clamp((along - trackStart - track.margin) / track.travel, 0, 1);
        moved(BarMode.vertical ? 1 - part : part);
    }

    // Asked to go up (1) or down (-1) from where it can't.
    function push(direction: int, held: bool) { give.push(direction, held); }

    // ── The slider ──
    // It swells out behind the icon first, then stretches away from it.
    Item {
        id: slider
        readonly property bool open: root._rested && root.chip.bar.openPanel !== "quick"
        onOpenChanged: {
            if (open) Osd.sliding = root.kind;
            else if (Osd.sliding === root.kind) Osd.sliding = "";
        }

        property real shown: open ? 1 : 0
        Behavior on shown {
            NumberAnimation {
                duration: Theme.time(slider.open ? 420 : 280)
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.4, 0, 0.1, 1, 1, 1]
            }
        }
        readonly property real swelling: 0.15    // the part of the motion in which it swells
        readonly property real swell: Utils.clamp(shown / swelling, 0, 1)
        readonly property real stretch: Math.max(0, (shown - swelling) / (1 - swelling))

        readonly property real fullSize: track.longest + (root.chip.bar.tight ? number.implicitHeight : 0)
        readonly property real size: fullSize * stretch

        visible: shown > 0
        implicitWidth: BarMode.vertical ? Theme.barSize : size
        implicitHeight: BarMode.vertical ? size : Theme.barSize

        BarText {
            id: number
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: track.top
            scale: Math.min(1, slider.stretch)
            transformOrigin: Item.Bottom
            visible: root.chip.bar.tight
            text: root.muted ? "󰝟" : root._percent
            color: root.muted ? Theme.red : Theme.accent
        }

        // It reaches from where it has stretched to, to the far side of the icon.
        Item {
            id: track
            readonly property int longest: 66            // without the icon
            readonly property int thickness: BarMode.vertical ? 16 : 12
            readonly property int rounding: Theme.rounded(BarMode.vertical ? 7 : 5)
            readonly property int margin: 5              // from either end to where the handle stops
            readonly property color fill: root.muted ? Theme.dim : Theme.fill

            readonly property real out: longest * slider.stretch
            readonly property real length: out + item.glyphEnd
            readonly property real travel: Math.max(1, length - 2 * margin)
            // Where the handle is: down the left, a higher level is further up.
            readonly property real part: BarMode.vertical ? 1 - root._level : root._level
            readonly property real handleAt: margin + travel * part

            x: BarMode.vertical ? 0 : slider.width - out
            y: BarMode.vertical ? slider.height - out : 0
            width: BarMode.vertical ? Theme.barSize : length
            height: BarMode.vertical ? length : Theme.barSize
            transform: [
                Scale {
                    xScale: slider.swell
                    yScale: slider.swell
                    origin.x: BarMode.vertical ? track.width / 2 : track.length - item.glyphEnd / 2
                    origin.y: BarMode.vertical ? track.length - item.glyphEnd / 2 : track.height / 2
                },
                Stretch { id: give; item: track; vertical: BarMode.vertical; reach: 1.5 }
            ]

            // The icon rests at its end of the slider. When the handle gets there it hops
            // to the other side of it, and rides along.
            readonly property real iconRest: out + item.glyphAt
            readonly property int iconReach: 9           // from the edge of a part to the middle of the icon
            // Judged at full length, so that it does not hop back and forth on the way out.
            readonly property bool passed: slider.stretch > 0.3
                && margin + (longest + item.glyphEnd - 2 * margin) * part + 4 > longest + item.glyphAt - iconReach
            property bool hopped: false
            readonly property real iconShift: hopped ? Math.max(iconReach, handleAt - 4 - iconReach) - iconRest : 0
            readonly property bool iconOnFill: slider.swell > 0.5 && hopped !== BarMode.vertical
            onPassedChanged: hop.restart()
            SequentialAnimation {
                id: hop
                NumberAnimation { target: item.glyph; property: "opacity"; to: 0; duration: Theme.time(60) }
                ScriptAction { script: track.hopped = track.passed }
                NumberAnimation { target: item.glyph; property: "opacity"; to: 1; duration: Theme.time(90) }
            }

            // Two parts with a gap between them for the handle. The filled part is the
            // lower one, or the left one.
            component Part: Rectangle {
                property real from: 0
                property real to: 0
                property int startRadius: 2
                property int endRadius: 2
                readonly property real size: Math.max(0, to - from)

                visible: size > 2
                x: BarMode.vertical ? (track.width - width) / 2 : from
                y: BarMode.vertical ? from : (track.height - height) / 2
                width: BarMode.vertical ? track.thickness : size
                height: BarMode.vertical ? size : track.thickness
                topLeftRadius: startRadius
                topRightRadius: BarMode.vertical ? startRadius : endRadius
                bottomLeftRadius: BarMode.vertical ? endRadius : startRadius
                bottomRightRadius: endRadius
            }
            Part {
                to: track.handleAt - 4
                startRadius: track.rounding
                color: BarMode.vertical ? Theme.accentTrack : track.fill
            }
            Part {
                from: track.handleAt + 4
                to: track.length
                endRadius: track.rounding
                color: BarMode.vertical ? track.fill : Theme.accentTrack
            }
            Rectangle {                  // the handle
                readonly property int thin: root.held ? 2 : 3
                x: BarMode.vertical ? (track.width - width) / 2 : track.handleAt - width / 2
                y: BarMode.vertical ? track.handleAt - height / 2 : (track.height - height) / 2
                width: BarMode.vertical ? 22 : thin
                height: BarMode.vertical ? thin : 14
                radius: 1.5
                color: track.fill
            }
        }
    }

    // ── The item ──
    BarItem {
        id: item
        glyph.color: track.iconOnFill ? Theme.ink : slider.swell > 0.5 ? (root.muted ? Theme.fg : Theme.accent) : item.ink
        glyph.fades: slider.swell === 0
        glyph.shift: BarMode.vertical ? Qt.point(0, track.iconShift) : Qt.point(track.iconShift, 0)
        label: root.chip.bar.tight || root.muted ? "" : root._percent + "%"
        onClicked: root.clicked()
        onRightClicked: root.rightClicked()
        onMiddleClicked: root.middleClicked()
        onScrolled: steps => root.scrolled(steps)
    }
}
