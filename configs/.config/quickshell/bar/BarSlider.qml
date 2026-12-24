import QtQuick
import qs.services

// A bar item for a level. Resting the pointer on it grows a small slider out
// of the icon, which stays where it is; down the left, the number comes with it.
// BarWindow handles the pointer on the slider, and says when it is over or held.
BarStrip {
    id: root

    property string kind: ""             // volume | brightness
    property real value: 0               // 0..1
    property bool muted: false
    property bool blocked: false         // keep the slider in
    property alias icon: item.icon
    property alias color: item.color
    signal moved(real v)
    signal clicked()
    signal rightClicked()
    signal middleClicked()
    signal scrolled(int step)

    property bool over: false
    property bool held: false
    readonly property bool open: slider.open
    // Where the slider is along the bar, and how long.
    readonly property real trackStart: parent.parent.start + (BarMode.vertical ? y + slider.height : x + slider.width) - track.out
    readonly property alias trackLength: track.length
    readonly property real iconStart: track.out       // along the slider, where the icon rests
    function moveTo(along: real) {
        const v = (along - trackStart - track.margin) / track.travel;
        moved(Math.max(0, Math.min(1, BarMode.vertical ? 1 - v : v)));
    }

    readonly property string percent: Math.round(value * 100)
    readonly property real at: Math.max(0, Math.min(1, value))
    // How much longer it is about to get; negative while the slider goes back in.
    readonly property real pending: slider.open ? slider.full - slider.size : -slider.size

    // ── Opens after a moment, and stays for as long as it is dragged ──
    property bool rested: false
    readonly property real start: parent.parent.start + (BarMode.vertical ? parent.y + y : parent.x + x)
    readonly property real pointer: parent.parent.parent.parent.pointer
    readonly property bool hovered: pointer >= start && pointer < start + (BarMode.vertical ? height : width)
    readonly property bool wanted: hovered || over || held
    onWantedChanged: wait.restart()
    Timer {
        id: wait
        interval: root.wanted ? 250 : 200
        onTriggered: root.rested = root.wanted
    }

    // It swells out behind the icon first, then stretches away from it.
    Item {
        id: slider
        property bool open: root.rested && !root.blocked
        property real shown: open ? 1 : 0
        Behavior on shown {
            NumberAnimation {
                duration: slider.open ? 420 : 280
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.4, 0, 0.1, 1, 1, 1]
            }
        }
        readonly property real first: 0.15       // the part of the motion that swells
        readonly property real swell: Math.max(0, Math.min(1, shown / first))
        readonly property real stretch: Math.max(0, (shown - first) / (1 - first))
        readonly property real full: track.longest + (BarMode.vertical ? number.implicitHeight : 0)
        readonly property real size: full * stretch
        visible: shown > 0
        implicitWidth: BarMode.vertical ? Theme.barSize : size
        implicitHeight: BarMode.vertical ? size : Theme.barSize
        onOpenChanged: {
            if (open) Osd.sliding = root.kind;
            else if (Osd.sliding === root.kind) Osd.sliding = "";
        }
        BarText {
            id: number
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: track.top
            scale: Math.min(1, slider.stretch)
            transformOrigin: Item.Bottom
            visible: BarMode.vertical
            text: root.muted ? "󰝟" : root.percent
            color: root.muted ? Theme.red : Theme.accent
        }
        // It reaches from where it has stretched to, to the far side of the icon.
        Item {
            id: track
            readonly property int longest: 66
            readonly property real out: longest * slider.stretch
            readonly property real length: out + item.glyphEnd
            readonly property int margin: 5
            readonly property int thickness: BarMode.vertical ? 16 : 12
            readonly property int rounding: BarMode.vertical ? 7 : 5
            readonly property real travel: Math.max(1, length - 2 * margin)
            readonly property color ink: root.muted ? Theme.dim : Theme.accent
            readonly property real part: BarMode.vertical ? 1 - root.at : root.at    // of the way along
            readonly property real knob: margin + travel * part

            x: BarMode.vertical ? 0 : slider.width - out
            y: BarMode.vertical ? slider.height - out : 0
            width: BarMode.vertical ? Theme.barSize : length
            height: BarMode.vertical ? length : Theme.barSize
            transform: Scale {
                xScale: slider.swell
                yScale: slider.swell
                origin.x: BarMode.vertical ? track.width / 2 : track.length - item.glyphEnd / 2
                origin.y: BarMode.vertical ? track.length - item.glyphEnd / 2 : track.height / 2
            }

            // ── The icon rests at its end of the slider. When the handle gets there it hops
            // to the other side of it, and rides along. ──
            readonly property real rest: out + item.glyphAt
            readonly property int reach: 9              // from the edge of a part to the middle of the icon
            // Judged at full length, so that it does not hop back and forth on the way out.
            readonly property bool passed: slider.stretch > 0.3
                && margin + (longest + item.glyphEnd - 2 * margin) * part + 4 > longest + item.glyphAt - reach
            property bool hopped: false
            readonly property real shift: hopped ? Math.max(reach, knob - 4 - reach) - rest : 0
            readonly property bool onFill: slider.swell > 0.5 && hopped !== BarMode.vertical
            onPassedChanged: hop.restart()
            SequentialAnimation {
                id: hop
                NumberAnimation { target: item.glyph; property: "opacity"; to: 0; duration: 60 }
                ScriptAction { script: track.hopped = track.passed }
                NumberAnimation { target: item.glyph; property: "opacity"; to: 1; duration: 90 }
            }

            // Two parts with a gap between them for the handle, which is wider than they
            // are. The filled part is the lower one, or the left one.
            component Part: Rectangle {
                property real from: 0
                property real to: 0
                property int startRadius: 2
                property int endRadius: 2
                readonly property real size: Math.max(0, to - from)
                visible: size > 2
                topLeftRadius: startRadius
                topRightRadius: BarMode.vertical ? startRadius : endRadius
                bottomLeftRadius: BarMode.vertical ? endRadius : startRadius
                bottomRightRadius: endRadius
                x: BarMode.vertical ? (track.width - width) / 2 : from
                y: BarMode.vertical ? from : (track.height - height) / 2
                width: BarMode.vertical ? track.thickness : size
                height: BarMode.vertical ? size : track.thickness
            }
            Part {
                to: track.knob - 4
                startRadius: track.rounding
                color: BarMode.vertical ? Theme.accentSoft : track.ink
            }
            Part {
                from: track.knob + 4
                to: track.length
                endRadius: track.rounding
                color: BarMode.vertical ? track.ink : Theme.accentSoft
            }
            Rectangle {
                readonly property int thin: root.held ? 2 : 3
                width: BarMode.vertical ? 22 : thin
                height: BarMode.vertical ? thin : 14
                x: BarMode.vertical ? (track.width - width) / 2 : track.knob - width / 2
                y: BarMode.vertical ? track.knob - height / 2 : (track.height - height) / 2
                radius: 1.5
                color: track.ink
            }
        }
    }
    BarItem {
        id: item
        glyph.color: track.onFill ? Theme.ink : slider.swell > 0.5 ? track.ink : item.ink
        glyph.fades: slider.swell === 0
        glyph.shift: BarMode.vertical ? Qt.point(0, track.shift) : Qt.point(track.shift, 0)
        label: BarMode.vertical || root.muted ? "" : root.percent + "%"
        onClicked: root.clicked()
        onRightClicked: root.rightClicked()
        onMiddleClicked: root.middleClicked()
        onScrolled: step => root.scrolled(step)
    }
}
