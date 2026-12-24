import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

// Full-screen power overlay, mirrored on every monitor. Keys: l lock, s sleep,
// e exit, r reboot, p power off, Esc or a click on the backdrop closes. Exit,
// reboot and power off ask for a second click (or second keypress) before
// running. The copy on the focused monitor takes the keyboard; every copy
// takes clicks, and the confirm state is shared between them.
Scope {
    id: root

    readonly property bool shown: Panels.active === "power"
    property string armed: ""

    onShownChanged: if (shown) armed = ""

    readonly property var actions: [
        { id: "lock",     key: "l", icon: "󰌾", label: "Lock",      confirm: false, cmd: "hyprlock" },
        { id: "suspend",  key: "s", icon: "󰒲", label: "Sleep",     confirm: false, cmd: "systemctl suspend" },
        { id: "exit",     key: "e", icon: "󰗽", label: "Exit",      confirm: true,  cmd: "hyprshutdown" },
        { id: "reboot",   key: "r", icon: "󰜉", label: "Reboot",    confirm: true,  cmd: "hyprshutdown -t 'Restarting...' -p 'systemctl reboot'" },
        { id: "poweroff", key: "p", icon: "󰐥", label: "Power off", confirm: true,  cmd: "hyprshutdown -t 'Shutting down...' -p 'systemctl poweroff'" }
    ]

    function activate(a) {
        if (a.confirm && armed !== a.id) {
            armed = a.id;
            return;
        }
        Panels.close();
        Commands.run(a.cmd);
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool shown: root.shown
            readonly property bool hasKeyboard: shown && modelData === Panels.screen

            screen: modelData
            visible: false
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell"
            WlrLayershell.keyboardFocus: hasKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            onShownChanged: {
                if (shown) {
                    hideTimer.stop();
                    visible = true;
                    if (hasKeyboard) backdrop.forceActiveFocus();
                } else {
                    hideTimer.restart();
                }
            }
            Timer {
                id: hideTimer
                interval: 200
                onTriggered: win.visible = false
            }

            Rectangle {
                id: backdrop
                anchors.fill: parent
                color: Theme.scrim
                focus: true
                opacity: win.shown ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                Keys.onPressed: e => {
                    if (e.isAutoRepeat) return;      // holding a key does not confirm it
                    if (e.key === Qt.Key_Escape) { Panels.close(); return; }
                    for (const a of root.actions)
                        if (e.text === a.key) root.activate(a);
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Panels.close()
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 24
                    scale: win.shown ? 1 : 0.94
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    Row {
                        spacing: 18
                        Repeater {
                            model: root.actions
                            Rectangle {
                                required property var modelData
                                readonly property bool isArmed: root.armed === modelData.id
                                width: 110
                                height: 120
                                radius: 14
                                color: isArmed ? Theme.red : (mouse.containsMouse ? Theme.surfaceHi : Theme.bg)
                                border.color: Theme.windowBorder
                                border.width: Theme.borderWidth
                                Behavior on color { ColorAnimation { duration: 120 } }

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 8
                                    Txt {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.icon
                                        font.pixelSize: 36
                                        color: parent.parent.isArmed ? Theme.overRed : Theme.fg
                                    }
                                    Txt {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: parent.parent.isArmed ? "Again to confirm" : modelData.label
                                        font.pixelSize: parent.parent.isArmed ? 10 : 12
                                        font.bold: true
                                        color: parent.parent.isArmed ? Theme.overRed : Theme.fg
                                    }
                                    Txt {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.key
                                        font.pixelSize: 10
                                        color: parent.parent.isArmed ? Theme.overRed : Theme.dim
                                    }
                                }

                                MouseArea {
                                    id: mouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.activate(parent.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
