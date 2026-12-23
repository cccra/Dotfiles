import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// A panel that drops down below Waybar, or rises from the bottom of the screen.
// Closes on Escape or on a click anywhere outside it.
PanelWindow {
    id: win

    required property string name
    readonly property bool shown: Panels.active === name

    screen: Panels.screen
    visible: false
    color: "transparent"

    readonly property bool fromBottom: panel.edge === "bottom"
    anchors.top: !fromBottom
    anchors.bottom: fromBottom
    anchors.left: panel.edge === "left"
    anchors.right: panel.edge === "right"
    margins.top: 2
    margins.bottom: 4
    margins.left: 4
    margins.right: 4

    implicitWidth: panel.panelWidth
    implicitHeight: panel.height + 2 * Theme.pad

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // Keep the window mapped until the fade-out has finished.
    onShownChanged: {
        if (shown) {
            hideTimer.stop();
            panel.active = true;
            visible = true;
            card.forceActiveFocus();
        } else {
            hideTimer.restart();
        }
    }
    Timer {
        id: hideTimer
        interval: 180
        onTriggered: win.visible = false
    }

    HyprlandFocusGrab {
        windows: [win]
        active: win.shown && win.visible
        onCleared: Panels.dismiss(win.name)
    }

    Rectangle {
        id: card
        anchors.fill: parent
        color: Theme.bg
        radius: Theme.radius
        border.color: Theme.windowBorder
        border.width: Theme.borderWidth
        focus: true
        Keys.forwardTo: panel.item ? [panel.item] : []
        Keys.onEscapePressed: Panels.close()

        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        transform: Translate {
            y: win.shown ? 0 : win.fromBottom ? 10 : -10
            Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }

        PanelLoader {
            id: panel
            x: Theme.pad
            y: Theme.pad
            name: win.name
            shown: win.shown
            screen: win.screen
        }
    }
}
