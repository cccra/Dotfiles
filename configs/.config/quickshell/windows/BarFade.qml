import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.services

// Has the windows fade under a bar that lies over them, so that it stands out from them as it does
// from the wallpaper. Hyprland can't fade a part of a window, so this draws the wallpaper over
// them, where the desktop has it, and lets that go softly past the bar.
//
// It has a window of its own, below the stage and the strip, for panels and chips to have it behind
// them like the windows. The glass of the stage is worked out again with each frame drawn here,
// so it only draws while the bar comes or goes. It stays there while it is empty, as windows
// stack in the order in which they come.
PanelWindow {
    id: root

    property bool over: false            // there are windows below the bar
    property real out: 0                 // how far the bar has come out, 0 to 1

    readonly property real _strength: 0.75   // some of the windows still shows
    readonly property int _past: 44      // how far past the bar windows are whole again
    readonly property int _depth: Theme.barZone + _past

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

    Item {
        anchors.fill: parent
        visible: root.out > 0 && opacity > 0
        opacity: root.over ? root._strength : 0
        Behavior on opacity { NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic } }
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: fade
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        // Cut to fill the monitor, as `awww` does.
        Image {
            width: root.screen?.width ?? 0
            height: root.screen?.height ?? 0
            source: Wallpapers.shown && (BarMode.hidden || root.over) ? "file://" + Wallpapers.shown : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
        }
    }

    // Where the wallpaper shows. It comes and goes with the bar.
    ShaderEffectSource {
        id: fade
        anchors.fill: parent
        visible: false
        sourceItem: area
        hideSource: true
    }
    Item {
        id: area
        anchors.fill: parent

        component Stop: GradientStop {
            required property real part  // of the way past the bar
            required property real shows
            position: (Theme.barZone + part * root._past) / root._depth
            color: Qt.rgba(0, 0, 0, shows)
        }
        Rectangle {
            readonly property real away: -root._depth * (1 - root.out)
            x: BarMode.vertical ? away : 0
            y: BarMode.vertical ? 0 : away
            width: parent.width
            height: parent.height
            gradient: Gradient {
                orientation: BarMode.vertical ? Gradient.Horizontal : Gradient.Vertical
                Stop { part: 0; shows: 1 }
                Stop { part: 0.2; shows: 0.9 }
                Stop { part: 0.4; shows: 0.65 }
                Stop { part: 0.6; shows: 0.35 }
                Stop { part: 0.8; shows: 0.1 }
                Stop { part: 1; shows: 0 }
            }
        }
    }
}
