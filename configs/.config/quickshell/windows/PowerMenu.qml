import QtQuick
import qs.services
import qs.widgets

// Lock, sleep, exit, reboot and power off, on every monitor. Each has a key as well as a
// button. Those that end the session ask for a second click or key press.
// They are listed in services/Commands.qml.
Overlay {
    id: root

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
        const action = Commands.session.find(action => action.key === event.text);
        if (action) activate(action);
    }

    content: Item {
        width: buttons.width
        height: buttons.height

        // Below all the buttons, so that none falls on the one beside it.
        Repeater {
            model: [...buttons.children].filter(child => child instanceof Rectangle)
            Shadow {
                required property Item modelData
                card: Qt.rect(modelData.x, modelData.y, modelData.width, modelData.height)
                corner: modelData.radius
            }
        }
        Row {
            id: buttons
            spacing: 18
            Repeater {
                model: Commands.session
                Rectangle {
                    id: button
                    required property var modelData
                    readonly property bool armed: root.armed === modelData.key

                    width: 110
                    height: 120
                    radius: Theme.radiusInner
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
}
