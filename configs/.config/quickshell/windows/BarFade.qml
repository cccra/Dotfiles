import QtQuick
import qs.services

// Sets the bar apart from windows that it lies over. It is as see-through as the chips, in a tone
// between their colour and that of text, so that they stand out on it as well. It lets go softly
// past them.
//
// The glass of the strip follows how solid things are: see `edge_cut` in hypr/tweaks.lua. So what
// is behind blurs all along the bar, and the blur lets go together with this. A window of its own
// would be blurred once more. Hyprland's own blur, which there is without the plugin for glass,
// would end in a line instead. So then this ends with the bar.
Rectangle {
    id: root

    property bool over: false            // there are windows below the bar
    property real out: 0                 // how far the bar has come out, 0 to 1
    property real beside: 0              // how far a card has grown out of the bar, 0 to 1

    // How far past the bar it goes: not at all beside a card, as those are below the strip.
    readonly property int most: 28
    readonly property bool _soft: Tweaks.now.glass && Tweaks.now.glass_ready || !Tweaks.now.blur
    readonly property real _past: _soft ? most * (1 - beside) : 0

    // Without any blur it has to hide more.
    readonly property real _strength: Tweaks.now.blur ? Theme.chip.a : Math.max(Theme.chip.a, 0.88)

    readonly property real _depth: Theme.barZone + _past
    width: BarMode.vertical ? _depth : parent.width
    height: BarMode.vertical ? parent.height : _depth
    x: BarMode.vertical ? _away : 0
    y: BarMode.vertical ? 0 : _away
    readonly property real _away: -_depth * (1 - out)

    opacity: _shown
    visible: out > 0 && opacity > 0
    property real _shown: over ? 1 : 0
    Behavior on _shown { NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic } }

    // It holds behind the chips. From there, `part` is how far it is on its way out.
    component Stop: GradientStop {
        property real part: 0
        property real left: 1
        readonly property real _held: (Theme.barZone - 3) / root._depth
        position: _held + (1 - _held) * part
        color: Qt.alpha(Theme.accentTrack, root._strength * left)
    }
    gradient: Gradient {
        orientation: BarMode.vertical ? Gradient.Horizontal : Gradient.Vertical
        Stop {}
        Stop { part: 0.2; left: 0.92 }
        Stop { part: 0.4; left: 0.7 }
        Stop { part: 0.6; left: 0.38 }
        Stop { part: 0.8; left: 0.12 }
        Stop { part: 1; left: 0 }
    }
}
