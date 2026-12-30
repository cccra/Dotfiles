import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// Sets the bar apart from windows that it lies over: a fade in the colour of the theme, from the
// screen edge to a little past the bar.
//
// It has a window of its own, since the glass of the strip would take it for a part of the
// chips. That is below the strip and above the stage, whose glass covers the monitor and would
// be worked out again with each frame drawn below it. So it falls on the panels too, but is all
// but gone where their padding ends. It is there even while it is empty, as windows stack in
// the order in which they come.
PanelWindow {
    id: root

    property bool over: false            // there are windows below the bar
    property real out: 0                 // how far the bar has come out, 0 to 1

    readonly property int _depth: Theme.barZone + 20
    readonly property real _held: Theme.barZone / _depth

    color: "transparent"
    anchors.top: true
    anchors.left: true
    anchors.right: !BarMode.vertical
    anchors.bottom: BarMode.vertical
    implicitWidth: BarMode.vertical ? _depth : screen?.width ?? 0
    implicitHeight: BarMode.vertical ? screen?.height ?? 0 : _depth
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-fade"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}                      // clicks pass through

    // It holds behind the chips, and lets go softly past them.
    component Stop: GradientStop {
        required property real strength
        color: Qt.alpha(Theme.bg, strength)
    }
    Rectangle {
        anchors.fill: parent
        opacity: root.out * shown
        property real shown: root.over ? 1 : 0
        Behavior on shown { NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic } }
        gradient: Gradient {
            orientation: BarMode.vertical ? Gradient.Horizontal : Gradient.Vertical
            Stop { position: 0; strength: 0.9 }
            Stop { position: 0.35; strength: 0.84 }
            Stop { position: root._held; strength: 0.6 }
            Stop { position: (1 + root._held) / 2; strength: 0.2 }
            Stop { position: 1; strength: 0 }
        }
    }
}
