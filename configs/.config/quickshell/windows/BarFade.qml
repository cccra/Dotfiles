import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.services

// Has the windows fade under a bar that lies over them, so that it stands out from them as it does
// from the wallpaper. Hyprland can't fade a part of a window, so this draws the wallpaper over
// them, where the desktop has it: all of it at the screen edge, and smoothly less to some way
// past the bar. The glass plugin blurs the windows below, and that lets go with it: see
// hyprland.lua.
//
// It has a window of its own, below the stage and the strip, for panels and chips to have it behind
// them like the windows. The glass of the stage is worked out again with each frame drawn here,
// so it only draws while the bar comes or goes. It stays there while it is empty, as windows
// stack in the order in which they come, but is thin while the bar does not come over windows,
// as its own glass costs by its size.
PanelWindow {
    id: root

    property bool ready: false           // the bar lies over windows when it is out
    property bool over: false            // and there are some below it
    property real out: 0                 // how far the bar has come out, 0 to 1

    readonly property bool settled: BarMode.vertical ? height > width : width > height     // along the edge in use

    // Windows are whole again some way past the bar. It looks deeper along the top, so it is less there.
    readonly property int _depth: Theme.barZone + (BarMode.vertical ? 66 : 56)
    readonly property int _size: ready || wallpaper.opacity > 0 ? _depth : 1

    color: "transparent"
    anchors.top: true
    anchors.left: true
    anchors.right: !BarMode.vertical
    anchors.bottom: BarMode.vertical
    implicitWidth: BarMode.vertical ? _size : screen?.width ?? 0
    implicitHeight: BarMode.vertical ? screen?.height ?? 0 : _size
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-fade"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}                      // clicks pass through

    Item {
        id: wallpaper
        anchors.fill: parent
        visible: root.out > 0 && opacity > 0
        opacity: root.over ? 1 : 0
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
            source: Wallpapers.shown && root.ready ? "file://" + Wallpapers.shown : ""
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

        Rectangle {
            readonly property real away: -root._depth * (1 - root.out)
            x: BarMode.vertical ? away : 0
            y: BarMode.vertical ? 0 : away
            width: parent.width
            height: parent.height
            gradient: Gradient {
                orientation: BarMode.vertical ? Gradient.Horizontal : Gradient.Vertical
                // It falls off fast as far as the bar goes, as the blur hides much of the windows by
                // itself. The blur is in full from 0.45 and eases off with the rest. The mask above
                // bends these: what shows is 1, 0.9, 0.66, 0.45, 0.31, 0.14, 0.05 and 0.
                GradientStop { position: 0; color: "black" }
                GradientStop { position: 0.08; color: Qt.rgba(0, 0, 0, 0.8) }
                GradientStop { position: 0.2; color: Qt.rgba(0, 0, 0, 0.61) }
                GradientStop { position: 0.35; color: Qt.rgba(0, 0, 0, 0.47) }
                GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0.37) }
                GradientStop { position: 0.7; color: Qt.rgba(0, 0, 0, 0.235) }
                GradientStop { position: 0.85; color: Qt.rgba(0, 0, 0, 0.135) }
                GradientStop { position: 1; color: "transparent" }
            }
        }
    }
}
