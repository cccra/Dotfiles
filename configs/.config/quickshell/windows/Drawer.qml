import QtQuick
import QtQuick.Shapes
import qs.services

// A card that grows out of a bar chip, drawn as one outline with it: the chip
// stays as a tab, and the card opens out from its far side with curved joins.
// With `from` null the card grows out of the screen edge. The border runs around the
// outside of both, so neither loses room to it.
//
// Geometry is in bar terms: `start`/`end` run along the bar and `near`/`far`
// away from its screen edge, so one outline serves a top bar and a left bar. With
// `fromBottom` the edge is the bottom of the screen, where there is no chip.
Item {
    id: d

    property bool vertical: false        // the bar is on the left, so grow rightwards
    property bool fromBottom: false
    property bool open: false
    property var from: null              // {key, start, end, near, far}
    property real bodyStart: 0
    property real bodyEnd: 0
    property real depth: 0               // how far the card reaches past the join
    default property alias content: holder.data

    property int join: 8                 // length of the neck between chip and card
    readonly property int curve: 8       // of the corners between them
    readonly property alias body: clipper
    readonly property real bodyFar: (from ? _chip.far + join : 0) + _depth

    // ── Motion: springs open slightly past its size, closes briskly ──
    property real progress: 0
    onOpenChanged: {
        grow.stop();
        grow.to = open ? 1 : 0;
        grow.duration = open ? 450 : 200;
        grow.easing.bezierCurve = open ? Theme.spring : [0.3, 0, 0.8, 0.15, 1, 1];
        grow.start();
    }
    NumberAnimation {
        id: grow
        target: d
        property: "progress"
        easing.type: Easing.BezierSpline
    }

    // Whether the outline is on screen, so the chip can give up its background.
    // The chip is in another window, which may draw sooner than this one: wait
    // until two frames have been shown with the outline in them.
    property int _frames: 0
    readonly property bool joined: progress > 0.15 && _frames >= 2
    onProgressChanged: if (progress <= 0.15) _frames = 0
    Connections {
        target: d.Window.window
        function onFrameSwapped() { if (d.progress > 0.15 && d._frames < 2) d._frames++; }
    }

    // Size changes glide while the card is open, and apply at once while closed.
    component Glide: NumberAnimation {
        duration: 350
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0, 0, 1, 1, 1]
    }
    property real _start: bodyStart
    property real _end: bodyEnd
    property real _depth: depth
    Behavior on _start { enabled: d.progress > 0; Glide {} }
    Behavior on _end { enabled: d.progress > 0; Glide {} }
    Behavior on _depth { enabled: d.progress > 0; Glide {} }

    readonly property bool resizing: Math.abs(_depth - depth) > 1 || Math.abs((_end - _start) - (bodyEnd - bodyStart)) > 1

    // The chip's own movements are followed exactly; a change to another chip
    // while open slides across to it.
    property var _was: null
    property var _to: null
    property real blend: 1
    readonly property var _chip: mix(_was, _to, blend)
    function mix(a, b, t) {
        if (!a || !b || t === 1) return b;
        const m = k => a[k] + (b[k] - a[k]) * t;
        return { start: m("start"), end: m("end"), near: m("near"), far: m("far") };
    }
    onFromChanged: {
        if (progress > 0 && from && _to && from.key !== _to.key) {
            _was = mix(_was, _to, blend);
            blend = 0;
            slide.restart();
        }
        _to = from;
    }
    Component.onCompleted: _to = from
    Glide {
        id: slide
        target: d
        property: "blend"
        to: 1
    }

    // ── Outline ──
    readonly property var edges: {
        const p = progress, chip = _chip;
        const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
        const lerp = (a, b) => a + (b - a) * p;
        const out = clamp(p * 4, 0, 1) * Theme.borderWidth / 2;   // to the middle of the border
        const corner = Theme.radius - Theme.borderWidth;          // inside the border
        if (!chip) {
            // The card keeps most of its length and lowers from the screen edge.
            const squeeze = (_end - _start) * 0.15 * (1 - p);
            const far = p * _depth;
            return { start: _start + squeeze - out, end: _end - squeeze + out, near: 0, far: far + out,
                     neck: clamp(far, 0, curve), turn: clamp(far / 2, 0, corner + out) };
        }
        const far = lerp(chip.far, chip.far + join + _depth) + out;
        const turn = lerp(Theme.chipRadius, corner) + out;
        const neck = clamp((far - chip.far) / 2, 0, join);
        return {
            chipStart: chip.start - out, chipEnd: chip.end + out, chipNear: chip.near - out, tip: Theme.chipRadius + out,
            start: Math.min(chip.start, lerp(chip.start, _start)) - out,
            end: Math.max(chip.end, lerp(chip.end, _end)) + out,
            near: Math.max(chip.near, Math.min(chip.far + neck - out, far - turn)), far: far, neck: neck, turn: turn
        };
    }

    // One side of the outline is worked out as points along (u) and away from (v)
    // the bar, then walked down the start side and back up the end side.
    readonly property string outline: {
        if (progress <= 0) return "";                // not on screen: nothing to follow
        const e = edges, k = 0.5523;                 // cubic approximation of a quarter circle
        const at = (u, v) => vertical ? v.toFixed(2) + " " + u.toFixed(2) : u.toFixed(2) + " " + (fromBottom ? height - v : v).toFixed(2);
        const line = p => "L" + at(p[0], p[1]);
        const bend = (a, c, b) => "C" + at(a[0] + (c[0] - a[0]) * k, a[1] + (c[1] - a[1]) * k) + " "
                                      + at(b[0] + (c[0] - b[0]) * k, b[1] + (c[1] - b[1]) * k) + " " + at(b[0], b[1]);
        // Points of a side: [from, corner, to] triples. `out` is -1 on the start side, 1 on the end side.
        const side = (chip, card, out) => {
            const bends = [];
            if (_chip) {
                const top = e.tip * Math.min(1, (_chip.far - _chip.near) / 12);
                const spread = Math.abs(card - chip);
                const shoulder = Math.max(0, Math.min(e.turn, e.far - e.turn - e.near));
                const rise = Math.min(e.neck, curve), reach = e.neck > 0 ? curve : 0;
                const a = reach ? Math.min(reach, spread * reach / (reach + shoulder)) : 0, b = Math.min(shoulder, spread - a);
                bends.push([[chip - out * top, e.chipNear], [chip, e.chipNear], [chip, e.chipNear + top]]);
                bends.push([[chip, e.near - rise], [chip, e.near], [chip + out * a, e.near]]);
                bends.push([[card - out * b, e.near], [card, e.near], [card, e.near + shoulder]]);
            } else {
                bends.push([[card + out * e.neck, -2], [card, -2], [card, e.neck]]);
            }
            bends.push([[card, e.far - e.turn], [card, e.far], [card - out * e.turn, e.far]]);
            return bends;
        };
        const down = side(e.chipStart, e.start, -1), up = side(e.chipEnd, e.end, 1).reverse();
        let path = "M" + at(down[0][0][0], down[0][0][1]);
        for (const [a, c, b] of down) path += line(a) + bend(a, c, b);
        for (const [a, c, b] of up) path += line(b) + bend(b, c, a);
        return path + "Z";
    }

    // A new path alone does not make the window repaint.
    onOutlineChanged: if (Window.window) Window.window.requestUpdate()
    Shape {
        id: shape
        anchors.fill: parent
        visible: d.progress > 0
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            readonly property real shade: Math.min(1, d.progress * 2)
            fillColor: {
                const mix = k => Theme.chip[k] + (Theme.bg[k] - Theme.chip[k]) * shade;
                return Qt.rgba(mix("r"), mix("g"), mix("b"), mix("a"));
            }
            strokeColor: Qt.alpha(Theme.windowBorder, shade)
            strokeWidth: Theme.borderWidth
            PathSvg { path: d.outline }
        }
    }

    // The content sits where it ends up, and the growing card uncovers it.
    Item {
        id: clipper
        readonly property real along: Math.max(0, d.edges.end - d.edges.start)
        readonly property real away: Math.max(0, d.edges.far - d.edges.near)
        visible: d.progress > 0
        clip: true
        x: d.vertical ? d.edges.near : d.edges.start
        y: d.vertical ? d.edges.start : d.fromBottom ? d.height - d.edges.far : d.edges.near
        width: d.progress > 0 ? (d.vertical ? away : along) : 0
        height: d.progress > 0 ? (d.vertical ? along : away) : 0
        opacity: Math.max(0, Math.min(1, d.progress * 2 - 0.7))

        Item {
            id: holder
            readonly property real join: d._chip ? d._chip.far + d.join : 0
            x: (d.vertical ? join : d._start) - clipper.x
            y: (d.vertical ? d._start : d.fromBottom ? d.height - d.depth : join) - clipper.y
            width: d.vertical ? d.depth : d.bodyEnd - d.bodyStart
            height: d.vertical ? d.bodyEnd - d.bodyStart : d.depth
        }
    }
}
