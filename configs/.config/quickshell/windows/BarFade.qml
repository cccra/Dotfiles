import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.services

// Has the windows fade out under a bar that lies over them, so that it is on the wallpaper as
// ever. Hyprland can't fade a part of a window, so this draws the wallpaper over them, where the
// desktop has it, and lets that go softly past the bar.
//
// It has a window of its own, for the glass of the chips to have it behind them. That is below
// the strip and above the stage, whose glass covers the monitor and would be worked out again
// with each frame drawn below it. So it leaves out the cards that are on the stage. It stays
// there while it is empty, as windows stack in the order in which they come.
PanelWindow {
    id: root

    property bool over: false            // there are windows below the bar
    property real out: 0                 // how far the bar has come out, 0 to 1
    required property var drawers        // panels and notifications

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
        opacity: root.over ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic } }
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskInverted: true
            maskSource: kept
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

    // Where the wallpaper is not to be: on windows further down, and on cards.
    ShaderEffectSource {
        id: kept
        anchors.fill: parent
        visible: false
        sourceItem: whole
        hideSource: true
    }
    Item {
        id: whole
        anchors.fill: parent

        // It comes and goes with the bar.
        component Stop: GradientStop {
            required property real part  // of the way past the bar
            required property real kept
            position: (Theme.barZone + part * root._past) / root._depth
            color: Qt.rgba(0, 0, 0, kept)
        }
        Rectangle {
            id: fade
            readonly property real away: -root._depth * (1 - root.out)
            x: BarMode.vertical ? away : 0
            y: BarMode.vertical ? 0 : away
            width: BarMode.vertical ? root._depth : parent.width
            height: BarMode.vertical ? parent.height : root._depth
            gradient: Gradient {
                orientation: BarMode.vertical ? Gradient.Horizontal : Gradient.Vertical
                Stop { part: 0; kept: 0 }
                Stop { part: 0.2; kept: 0.1 }
                Stop { part: 0.4; kept: 0.35 }
                Stop { part: 0.6; kept: 0.65 }
                Stop { part: 0.8; kept: 0.9 }
                Stop { part: 1; kept: 1 }
            }
        }
        Rectangle {
            x: BarMode.vertical ? fade.x + fade.width : 0
            y: BarMode.vertical ? 0 : fade.y + fade.height
            width: parent.width
            height: parent.height
            color: "black"
        }
        Repeater {
            model: root.drawers
            Shape {
                required property Drawer modelData
                visible: modelData.progress > 0 && !modelData.fromBottom
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "black"
                    strokeColor: "black"
                    strokeWidth: Theme.borderWidth || -1       // its border is half outside
                    PathSvg { path: modelData.outline }
                }
            }
        }
    }
}
