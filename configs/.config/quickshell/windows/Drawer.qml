import QtQuick
import QtQuick.Shapes
import qs.services

// A card that grows out of a bar chip, drawn as one outline with it: the chip
// stays as a tab, and the card opens out from its far side with curved joins.
// With `from` null the card grows out of the screen edge. While it is not `tied` the card is
// on its own, without a tab, and can be anywhere. The border runs around the
// outside of both, so neither loses room to it. PanelCard and Toasts are drawers.
//
// Geometry is in bar terms: `start` and `end` run along the bar, and `near` and `far`
// away from its screen edge, so one outline serves a top bar and a left bar. With
// `fromBottom` the edge is the bottom of the screen, where there is no chip.
Item {
    id: root

    property bool vertical: false        // the bar is on the left, so grow rightwards
    property bool fromBottom: false
    property bool open: false
    property var from: null              // the chip: { key, start, end, near, far }
    property real bodyStart: 0           // the card
    property real bodyEnd: 0
    property real depth: 0               // how far the card reaches past the join
    property bool tied: true             // to the chip
    property real lift: 0                // how much further from the bar the card is than when tied
    property int growTime: 450           // ms to open, about
    property int join: 8                 // length of the neck between chip and card
    readonly property int curve: 8       // of the corners between them
    default property alias content: holder.data

    readonly property alias body: clipper        // the part of the screen that the card takes now
    readonly property real bodyNear: _chip ? _chip.far + join + _lift : 0
    readonly property real bodyFar: bodyNear + _depth

    // What its shadow falls from: the card at its full size, with its border. The tab is left out,
    // as it is on the bar, and a card that grows out of the edge of the screen goes on beyond it.
    // It is there from when the card is nearly open until it has mostly closed, and null besides.
    // On the way in it does not follow the card, so that the shadow is drawn only once.
    readonly property var shade: {
        if (!_shaded) return null;
        const sides = _edgesAt(1);
        return { card: _cardOf(sides), corner: sides.turn, outline: _outlineOf(sides) };
    }
    // On the way out the shadow goes with the card, and fades.
    readonly property rect shadeNow: shade ? progress > _near ? shade.card : _cardOf(edges) : Qt.rect(0, 0, 0, 0)
    readonly property real shadeLeft: progress > _near ? 1 : Utils.clamp((progress - _far) / (_near - _far), 0, 1)
    readonly property real _near: 0.97
    readonly property real _far: 0.2
    property bool _shaded: false
    function _setShaded() {
        _shaded = _shaded ? progress > _far : open && progress > _near && !resizing;
    }
    onResizingChanged: _setShaded()
    function _cardOf(sides: var): rect {
        const half = Theme.borderWidth / 2;
        const near = _chip ? sides.near - half : -100;
        const start = sides.start - half;
        const along = sides.end + half - start, away = sides.far + half - near;
        return vertical ? Qt.rect(near, start, away, along)
            : Qt.rect(start, fromBottom ? height - near - away : near, along, away);
    }

    // ── Motion: springs open slightly past its size, closes briskly ──
    // It can turn round on the way: it slows down, and goes back from where it is.
    property real progress: 0            // 0 is closed, 1 is open
    property real _speed: 0              // of `progress`, in a second
    onProgressChanged: {
        if (progress <= 0.15) _frames = 0;
        _setShaded();
    }
    onOpenChanged: {
        _setShaded();
        if (Theme.time(1000) > 0) grow.start();
        else _arrive();
    }
    function _arrive() {
        grow.stop();
        _speed = 0;
        progress = open ? 1 : 0;
    }
    FrameAnimation {
        id: grow
        onTriggered: {
            const second = Theme.time(1000);         // how long one takes at the speed in use
            if (second === 0) return root._arrive();
            const time = Math.min(frameTime, 0.034) * 1000 / second;       // a late frame does not make it jump
            // Closing aims a little too far, so that it does not linger at the end.
            const [progress, speed] = root.open
                ? Utils.spring(root.progress, root._speed, 1, 9000 / root.growTime, 0.8, time)
                : Utils.spring(root.progress, root._speed, -0.1, 22, 1, time);
            const there = root.open ? Math.abs(1 - progress) < 0.001 && Math.abs(speed) < 0.02 : progress <= 0;
            if (there) return root._arrive();
            root._speed = speed;
            root.progress = Math.max(0, progress);
        }
    }

    // Whether the outline is on the screen, so that the chip can give up its background.
    // The chip is in another window, which may draw sooner than this one: wait
    // until two frames have been shown with the outline in them.
    readonly property bool joined: progress > 0.15 && _frames >= 2 && _tie === 1
    property int _frames: 0
    Connections {
        target: root.Window.window
        function onFrameSwapped() {
            if (root.progress <= 0.15 || root._frames >= 2) return;
            root._frames++;
            root.Window.window.requestUpdate();      // without animations nothing else asks for the second
        }
    }

    // Size changes glide while the card is open, and apply at once while it is closed.
    component Glide: NumberAnimation {
        duration: Theme.time(350)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0, 0, 1, 1, 1]
    }
    property real _start: bodyStart
    property real _end: bodyEnd
    property real _depth: depth
    property real _lift: lift
    Behavior on _start { enabled: root.progress > 0; Glide {} }
    Behavior on _end { enabled: root.progress > 0; Glide {} }
    Behavior on _depth { enabled: root.progress > 0; Glide {} }
    Behavior on _lift { enabled: root.progress > 0; Glide {} }
    readonly property bool resizing: Math.abs(_depth - depth) > 1
        || Math.abs((_end - _start) - (bodyEnd - bodyStart)) > 1

    // The tab draws into the card as that lets go of its chip, and comes out again once the
    // card is back in its place.
    readonly property bool _back: Math.abs(_start - bodyStart) < 1 && Math.abs(_end - bodyEnd) < 1
        && Math.abs(_lift - lift) < 1
    property bool _held: tied
    onTiedChanged: {
        if (tied) Qt.callLater(_hold);       // once the card knows where to go back to
        else _held = false;
    }
    on_BackChanged: _hold()
    function _hold() {
        _held = tied && (_held || _back || progress === 0);
    }
    property real _tie: _held ? 1 : 0    // how far it is out
    Behavior on _tie {
        enabled: root.progress > 0
        NumberAnimation { duration: Theme.time(100); easing.type: Easing.OutCubic }
    }

    // The chip's own movements are followed exactly. A change to another chip while open
    // slides across to it.
    readonly property var _chip: _between(_oldChip, _newChip, _moved)
    property var _oldChip: null
    property var _newChip: null
    property real _moved: 1              // 0 to 1, from the old one to the new one
    function _between(a: var, b: var, part: real): var {
        if (!a || !b || part === 1) return b;
        const mix = key => a[key] + (b[key] - a[key]) * part;
        return { start: mix("start"), end: mix("end"), near: mix("near"), far: mix("far") };
    }
    onFromChanged: {
        if (progress > 0 && from && _newChip && from.key !== _newChip.key) {
            _oldChip = _between(_oldChip, _newChip, _moved);
            _moved = 0;
            moving.restart();
        }
        _newChip = from;
    }
    Component.onCompleted: _newChip = from
    Glide {
        id: moving
        target: root
        property: "_moved"
        to: 1
    }

    // ── Outline ──
    // Where its sides are now, and where they are at `p`, which is as `progress`.
    readonly property var edges: _edgesAt(progress)
    function _edgesAt(p: real): var {
        const chip = _chip;
        const lerp = (a, b) => a + (b - a) * p;
        const out = Utils.clamp(p * 4, 0, 1) * Theme.borderWidth / 2;    // to the middle of the border
        const corner = Theme.radius - Theme.borderWidth;                 // inside the border

        if (!chip) {
            // The card keeps most of its length and lowers from the screen edge.
            const squeeze = (_end - _start) * 0.15 * (1 - p);
            const far = p * _depth;
            return {
                start: _start + squeeze - out,
                end: _end - squeeze + out,
                near: 0,
                far: far + out,
                neck: Utils.clamp(far, 0, curve),
                turn: Utils.clamp(far / 2, 0, corner + out),
                tie: 0
            };
        }
        const far = lerp(chip.far, chip.far + join + _depth) + out;
        const turn = lerp(Theme.chipRadius, corner) + out;
        const neck = Utils.clamp((far - chip.far) / 2, 0, join);
        const joined = {
            chipStart: chip.start - out,
            chipEnd: chip.end + out,
            chipNear: chip.near - out,
            tip: Theme.chipRadius + out,
            start: Math.min(chip.start, lerp(chip.start, _start)) - out,
            end: Math.max(chip.end, lerp(chip.end, _end)) + out,
            near: Math.max(chip.near, Math.min(chip.far + neck - out, far - turn)),
            far: far,
            neck: neck,
            turn: turn,
            tie: 1
        };
        if (_tie === 1) return joined;

        // On its own it opens out where it is.
        const squeeze = (_end - _start) * 0.05 * (1 - p);
        const alone = {
            start: _start + squeeze - out,
            end: _end - squeeze + out,
            near: bodyNear - out,
            far: bodyNear + p * _depth + out,
            neck: 0,
            tip: 0,
            turn: Utils.clamp(p * _depth / 2, 0, corner) + out,
            tie: 0
        };
        // There is no tab once the card has slid out from under the chip.
        if (_tie === 0 || chip.start < _start || chip.end > _end) return alone;
        alone.chipStart = joined.chipStart;
        alone.chipEnd = joined.chipEnd;
        alone.chipNear = alone.near;
        const between = {};
        for (const key in joined) between[key] = alone[key] + (joined[key] - alone[key]) * _tie;
        return between;
    }

    // The outline as an SVG path. One side is worked out as points along (u) and away
    // from (v) the bar, then walked down the start side and back up the end side.
    readonly property string outline: progress > 0 ? _outlineOf(edges) : ""     // else there is nothing to follow
    function _outlineOf(e: var): string {
        const k = 0.5523;                            // cubic approximation of a quarter circle

        const at = (u, v) => {
            const [x, y] = vertical ? [v, u] : [u, fromBottom ? height - v : v];
            return x.toFixed(2) + " " + y.toFixed(2);
        };
        const line = to => "L" + at(to[0], to[1]);
        const bend = (from, corner, to) =>
            "C" + at(from[0] + (corner[0] - from[0]) * k, from[1] + (corner[1] - from[1]) * k)
            + " " + at(to[0] + (corner[0] - to[0]) * k, to[1] + (corner[1] - to[1]) * k)
            + " " + at(to[0], to[1]);

        // The bends of a side: [from, corner, to] each. `out` is -1 on the start side, 1 on the end side.
        const side = (chip, card, out) => {
            const bends = [];
            if (_chip && e.tie === 0) {
                bends.push([[card - out * e.turn, e.near], [card, e.near], [card, e.near + e.turn]]);
            } else if (_chip) {
                const top = e.tip * Math.min(1, (_chip.far - _chip.near) / 12);
                const spread = Math.abs(card - chip);
                const shoulder = Math.max(0, Math.min(e.turn, e.far - e.turn - e.near));
                const rise = Math.min(e.neck, curve);
                const reach = e.neck > 0 ? curve * e.tie : 0;
                const a = reach ? Math.min(reach, spread * reach / (reach + shoulder)) : 0;
                const b = Math.min(shoulder, spread - a);
                bends.push([[chip - out * top, e.chipNear], [chip, e.chipNear], [chip, e.chipNear + top]]);
                bends.push([[chip, e.near - rise], [chip, e.near], [chip + out * a, e.near]]);
                bends.push([[card - out * b, e.near], [card, e.near], [card, e.near + shoulder]]);
            } else {
                bends.push([[card + out * e.neck, -2], [card, -2], [card, e.neck]]);
            }
            bends.push([[card, e.far - e.turn], [card, e.far], [card - out * e.turn, e.far]]);
            return bends;
        };
        const down = side(e.chipStart, e.start, -1);
        const up = side(e.chipEnd, e.end, 1).reverse();

        let path = "M" + at(down[0][0][0], down[0][0][1]);
        for (const [from, corner, to] of down) path += line(from) + bend(from, corner, to);
        for (const [from, corner, to] of up) path += line(to) + bend(to, corner, from);
        return path + "Z";
    }

    // A new path alone does not make the window draw again.
    onOutlineChanged: if (Window.window) Window.window.requestUpdate()
    Shape {
        anchors.fill: parent
        visible: root.progress > 0
        opacity: root._chip ? Math.max(root._tie, Math.min(1, root.progress * 3)) : 1     // alone it fades in
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            // From the chip's colour to the card's.
            readonly property real shade: Math.min(1, root.progress * 2)
            fillColor: {
                const mix = key => Theme.chip[key] + (Theme.bg[key] - Theme.chip[key]) * shade;
                return Qt.rgba(mix("r"), mix("g"), mix("b"), mix("a"));
            }
            strokeColor: Qt.alpha(Theme.windowBorder, shade)
            strokeWidth: Theme.borderWidth || -1      // none at 0
            PathSvg { path: root.outline }
        }
    }

    // ── Content: it sits where it ends up, and the growing card uncovers it ──
    Item {
        id: clipper
        readonly property real along: root.progress > 0 ? Math.max(0, root.edges.end - root.edges.start) : 0
        readonly property real away: root.progress > 0 ? Math.max(0, root.edges.far - root.edges.near) : 0
        x: root.vertical ? root.edges.near : root.edges.start
        y: root.vertical ? root.edges.start : root.fromBottom ? root.height - root.edges.far : root.edges.near
        width: root.vertical ? away : along
        height: root.vertical ? along : away
        visible: root.progress > 0
        clip: true
        opacity: Utils.clamp(root.progress * 2 - 0.7, 0, 1)

        Item {
            id: holder
            x: (root.vertical ? root.bodyNear : root._start) - clipper.x
            y: (root.vertical ? root._start : root.fromBottom ? root.height - root.depth : root.bodyNear) - clipper.y
            width: root.vertical ? root.depth : root.bodyEnd - root.bodyStart
            height: root.vertical ? root.bodyEnd - root.bodyStart : root.depth
        }
    }
}
