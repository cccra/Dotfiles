import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.services

// The drop shadow of a card, as Hyprland draws those of windows: as dark as is set along the
// edge of the card, and from there it fades out over the size that is set. Nothing of it is
// under the card, where it would show through.
//
// Glass and blur take whatever is drawn on their window for a part of the card. So a card on a
// window that has those gets its shadow in another one: see BarWindow.qml.
Item {
    id: root

    required property rect card          // with its border, in the parent of this
    property real corner: Theme.radius
    property string outline: ""          // the shape of the card as an SVG path there, if it is not just that

    // How far it goes past the card, and past where its corners start to turn.
    readonly property real _reach: Theme.shadowSize + Theme.shadowDrop
    readonly property real _fade: Theme.shadowSize + corner

    visible: Theme.shadowSize > 0 && opacity > 0 && card.width > 0 && card.height > 0
    x: Math.floor(card.x - _reach)
    y: Math.floor(card.y - _reach)
    width: Math.ceil(card.width + 2 * _reach) + 1
    height: Math.ceil(card.height + 2 * _reach) + 1

    // From the middle of a corner outwards. The power of 2 is `render_power` in hyprland.lua.
    component Stop: GradientStop {
        required property real part      // of the way out
        position: root._fade > 0 ? (root.corner + part * Theme.shadowSize) / root._fade : 0
        color: Qt.rgba(0, 0, 0, Math.pow(1 - part, 2))
    }
    readonly property list<GradientStop> _stops: [
        Stop { part: 0 }, Stop { part: 0.2 }, Stop { part: 0.4 }, Stop { part: 0.6 }, Stop { part: 0.8 }, Stop { part: 1 }
    ]
    // A part of it, which fades out from one point or line to another.
    component Part: ShapePath {
        id: part
        required property rect area
        strokeWidth: -1
        PathRectangle { x: part.area.x; y: part.area.y; width: part.area.width; height: part.area.height }
    }
    component Corner: Part {
        id: turn
        required property real atX
        required property real atY
        fillGradient: RadialGradient {
            centerX: turn.atX; centerY: turn.atY
            focalX: turn.atX; focalY: turn.atY
            centerRadius: root._fade
            stops: root._stops
        }
    }
    component Side: Part {
        id: side
        required property point from
        required property point to
        fillGradient: LinearGradient {
            x1: side.from.x; y1: side.from.y
            x2: side.to.x; y2: side.to.y
            stops: root._stops
        }
    }

    Item {
        anchors.fill: parent
        opacity: Theme.shadowStrength
        layer.enabled: root.visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskInverted: true
            maskSource: cut
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        Shape {
            id: shade
            anchors.fill: parent

            // Its outer sides, and where its corners start.
            readonly property real west: root.card.x - root.x - Theme.shadowSize
            readonly property real north: root.card.y - root.y - Theme.shadowSize + Theme.shadowDrop
            readonly property real east: west + root.card.width + 2 * Theme.shadowSize
            readonly property real south: north + root.card.height + 2 * Theme.shadowSize
            readonly property real f: root._fade
            readonly property real l: west + f
            readonly property real t: north + f
            readonly property real r: Math.max(l, east - f)
            readonly property real b: Math.max(t, south - f)

            Corner { atX: shade.l; atY: shade.t; area: Qt.rect(shade.west, shade.north, shade.f, shade.f) }
            Corner { atX: shade.r; atY: shade.t; area: Qt.rect(shade.r, shade.north, shade.f, shade.f) }
            Corner { atX: shade.l; atY: shade.b; area: Qt.rect(shade.west, shade.b, shade.f, shade.f) }
            Corner { atX: shade.r; atY: shade.b; area: Qt.rect(shade.r, shade.b, shade.f, shade.f) }
            Side { from: Qt.point(0, shade.t); to: Qt.point(0, shade.north); area: Qt.rect(shade.l, shade.north, shade.r - shade.l, shade.f) }
            Side { from: Qt.point(0, shade.b); to: Qt.point(0, shade.south); area: Qt.rect(shade.l, shade.b, shade.r - shade.l, shade.f) }
            Side { from: Qt.point(shade.l, 0); to: Qt.point(shade.west, 0); area: Qt.rect(shade.west, shade.t, shade.f, shade.b - shade.t) }
            Side { from: Qt.point(shade.r, 0); to: Qt.point(shade.east, 0); area: Qt.rect(shade.r, shade.t, shade.f, shade.b - shade.t) }
            Part { fillColor: "black"; area: Qt.rect(shade.l, shade.t, shade.r - shade.l, shade.b - shade.t) }
        }
    }

    // What the card covers. Its border hides the seam. Only the mask is drawn from it, and not the
    // thing itself: with `visible: false` a Shape would not follow its path.
    ShaderEffectSource {
        id: cut
        anchors.fill: parent
        visible: false
        sourceItem: covered
        hideSource: true
    }
    Item {
        id: covered
        anchors.fill: parent

        Rectangle {
            visible: root.outline === ""
            x: root.card.x - root.x + inset
            y: root.card.y - root.y + inset
            width: root.card.width - 2 * inset
            height: root.card.height - 2 * inset
            radius: root.corner - inset
            readonly property real inset: Theme.borderWidth / 2
        }
        Shape {
            visible: root.outline !== ""
            x: -root.x
            y: -root.y
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: "black"
                PathSvg { path: root.outline }
            }
        }
    }
}
