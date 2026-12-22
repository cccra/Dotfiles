import QtQuick
import Quickshell
import Quickshell.Wayland

// The volume and brightness readout under Waybar. Clicks pass through it.
PanelWindow {
    id: osd

    readonly property bool shown: Levels.shown
    onShownChanged: {
        if (shown) {
            unmapTimer.stop();
            if (!visible) screen = Levels.screen;
            visible = true;
        } else {
            unmapTimer.restart();
        }
    }
    // Keep the window mapped until the fade-out has finished.
    Timer {
        id: unmapTimer
        interval: 400
        onTriggered: osd.visible = false
    }

    visible: false
    color: "transparent"
    anchors.top: true
    margins.top: 8
    implicitWidth: 340                   // room for the pill to spring past its size
    implicitHeight: 76
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    OsdCard {
        anchors.centerIn: parent
        shown: osd.shown
    }
}
