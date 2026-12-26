import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// Something in the middle of the screen, over a dimmed background. Esc or a click beside
// it closes it. PowerMenu and KeysOverlay are overlays.
//
// Keys go to the item in the content that has `focus: true`, if any, and what it does not
// use comes here.
Scope {
    id: root

    required property string name        // as in Panels
    required property Component content
    property bool everywhere: false      // on every monitor, instead of only the focused one
    readonly property bool open: Panels.active === name
    signal keyPressed(event: var)        // any key but Esc

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window

            required property ShellScreen modelData
            readonly property bool focused: modelData === Panels.screen
            readonly property bool shown: root.open && (root.everywhere || focused)

            screen: modelData
            visible: false
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell"
            WlrLayershell.keyboardFocus: shown && focused ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // The window goes once it has faded.
            onShownChanged: {
                if (!shown) return hiding.restart();
                hiding.stop();
                visible = true;
                if (focused) loader.forceActiveFocus();
            }
            Timer {
                id: hiding
                interval: Theme.time(200)
                onTriggered: window.visible = false
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.scrim
                opacity: window.shown ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.time(180); easing.type: Easing.OutCubic } }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) Panels.close();
                    else root.keyPressed(event);
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: Panels.close()
                }

                Loader {
                    id: loader
                    focus: true
                    anchors.centerIn: parent
                    active: window.visible
                    sourceComponent: root.content
                    // Shrinks to fit a small screen.
                    readonly property real fit: Math.min(1, (parent.width - 32) / width, (parent.height - 32) / height)
                    scale: fit * (window.shown ? 1 : 0.94)
                    Behavior on scale { NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}
