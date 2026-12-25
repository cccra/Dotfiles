import QtQuick
import qs.services
import qs.widgets

// Lock, sleep, exit, reboot and power off, on every monitor. Each has a key as well as a
// button. Those that end the session ask for a second click or key press.
Overlay {
    id: root

    readonly property var actions: [
        { key: "l", icon: "󰌾", label: "Lock", confirm: false, command: "hyprlock" },
        { key: "s", icon: "󰒲", label: "Sleep", confirm: false, command: "systemctl suspend" },
        { key: "e", icon: "󰗽", label: "Exit", confirm: true, command: "hyprshutdown" },
        { key: "r", icon: "󰜉", label: "Reboot", confirm: true,
          command: "hyprshutdown -t 'Restarting...' -p 'systemctl reboot'" },
        { key: "p", icon: "󰐥", label: "Power off", confirm: true,
          command: "hyprshutdown -t 'Shutting down...' -p 'systemctl poweroff'" }
    ]

    property string armed: ""            // the key of the action that waits for a second press
    onOpenChanged: if (open) armed = ""

    function activate(action: var) {
        if (action.confirm && armed !== action.key) {
            armed = action.key;
            return;
        }
        Panels.close();
        Commands.run(action.command);
    }

    name: "power"
    everywhere: true
    onKeyPressed: event => {
        if (event.isAutoRepeat) return;  // holding a key does not confirm it
        const action = actions.find(action => action.key === event.text);
        if (action) activate(action);
    }

    content: Row {
        spacing: 18
        Repeater {
            model: root.actions
            Rectangle {
                id: button
                required property var modelData
                readonly property bool armed: root.armed === modelData.key

                width: 110
                height: 120
                radius: 14
                color: armed ? Theme.red : mouse.containsMouse ? Theme.surfaceHi : Theme.bg
                border.color: Theme.windowBorder
                border.width: Theme.borderWidth
                Behavior on color { ColorAnimation { duration: Theme.time(120) } }

                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: button.modelData.icon
                        font.pixelSize: 36
                        color: button.armed ? Theme.overRed : Theme.fg
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: button.armed ? "Again to confirm" : button.modelData.label
                        font.pixelSize: button.armed ? Theme.fontSmall : Theme.fontSize
                        font.bold: true
                        color: button.armed ? Theme.overRed : Theme.fg
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: button.modelData.key
                        font.pixelSize: Theme.fontSmall
                        color: button.armed ? Theme.overRed : Theme.dim
                    }
                }
                ClickArea {
                    id: mouse
                    onClicked: root.activate(button.modelData)
                }
            }
        }
    }
}
