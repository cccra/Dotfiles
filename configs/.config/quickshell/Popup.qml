import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// A panel that drops down below Waybar. Children go into a column inside the card.
// Closes on Escape or on a click anywhere outside it.
PanelWindow {
    id: win

    required property string name
    property string edge: "right"        // left | center | right
    property int panelWidth: 320
    default property alias content: body.data
    readonly property bool shown: Panels.active === name

    screen: Panels.screen
    visible: false
    color: "transparent"

    anchors.top: true
    anchors.left: edge === "left"
    anchors.right: edge === "right"
    margins.top: 2
    margins.left: 4
    margins.right: 4

    implicitWidth: panelWidth
    implicitHeight: body.implicitHeight + 2 * Theme.pad

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // Keep the window mapped until the fade-out has finished.
    onShownChanged: {
        if (shown) {
            hideTimer.stop();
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
        Keys.onEscapePressed: Panels.close()

        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        transform: Translate {
            y: win.shown ? 0 : -10
            Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }

        Column {
            id: body
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Theme.pad
            spacing: Theme.spacing
        }
    }
}
