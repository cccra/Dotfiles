import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.services
import qs.widgets

// Full-screen keybinding cheatsheet on the focused monitor, read from Hyprland each
// time it opens: every bind in hyprland.lua with a "Group: what it does" description.
// Each group has a colour of its own. Esc or a click closes.
Scope {
    id: root

    readonly property bool shown: Panels.active === "keys"
    onShownChanged: if (shown) proc.running = true

    readonly property int columnCount: 3
    property var columns: []             // [[{name, hue, rows: [{mods, keys, label}]}]]

    readonly property var modNames: [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]]
    readonly property var keyNames: ({
        "return": "Enter", backspace: "Backspace", escape: "Esc", space: "Space", tab: "Tab",
        minus: "-", equal: "=", comma: ",", period: ".",
        "mouse:272": "Left drag", "mouse:273": "Right drag", mouse_down: "Scroll", mouse_up: "Scroll"
    })

    function read(binds: var): void {
        const groups = {};
        for (const b of binds) {
            const described = (b.description || "").match(/^([^:]+): (.+)$/);
            if (!described) continue;
            const name = described[1], label = described[2];
            const mods = modNames.filter(m => b.modmask & m[0]).map(m => m[1]);
            const key = keyNames[b.key.toLowerCase()] || b.key.replace(/^XF86/, "");
            const rows = groups[name] = groups[name] || [];
            const same = rows.find(r => r.label === label && r.mods.join() === mods.join());
            if (!same) rows.push({ mods: mods, keys: [key], label: label });
            else if (!same.keys.includes(key)) same.keys.push(key);
        }
        const names = Object.keys(groups);   // in the order of hyprland.lua, which gives the colours
        // The longest group first, each into the shortest column so far.
        const out = Array.from({ length: columnCount }, () => ({ size: 0, groups: [] }));
        for (const name of names.slice().sort((a, b) => groups[b].length - groups[a].length)) {
            const column = out.reduce((a, b) => b.size < a.size ? b : a);
            column.groups.push({ name: name, hue: names.indexOf(name), rows: groups[name] });
            column.size += groups[name].length + 2;
        }
        columns = out.map(c => c.groups);
    }

    Process {
        id: proc
        command: ["hyprctl", "-j", "binds"]
        stdout: StdioCollector {
            onStreamFinished: {
                const binds = Utils.parseJson(text);
                if (Array.isArray(binds)) root.read(binds);
            }
        }
    }

    component Key: Rectangle {
        property alias text: label.text
        property bool mod: false
        property color hue: Theme.accent
        width: Math.max(height, label.implicitWidth + 10)
        height: 18
        radius: 5
        color: mod ? Theme.surfaceHi : Qt.alpha(hue, 0.2)
        Txt {
            id: label
            anchors.centerIn: parent
            font.pixelSize: Theme.fontSmall
            color: parent.mod ? Theme.fg : parent.hue
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool shown: root.shown && modelData === Panels.screen

            screen: modelData
            visible: false
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell"
            WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            onShownChanged: {
                if (shown) {
                    hideTimer.stop();
                    visible = true;
                    backdrop.forceActiveFocus();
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

                Keys.onEscapePressed: Panels.close()

                MouseArea {
                    anchors.fill: parent
                    onClicked: Panels.close()
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: sheet.width + 48
                    height: sheet.height + 48
                    radius: Theme.radius
                    color: Theme.bg
                    border.color: Theme.windowBorder
                    border.width: Theme.borderWidth
                    // Shrinks to fit a small screen.
                    readonly property real fit: Math.min(1, (backdrop.width - 32) / width, (backdrop.height - 32) / height)
                    scale: fit * (win.shown ? 1 : 0.94)
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    Row {
                        id: sheet
                        anchors.centerIn: parent
                        spacing: 32

                        Repeater {
                            model: root.columns
                            Column {
                                required property var modelData
                                spacing: 20

                                Repeater {
                                    model: parent.modelData
                                    Column {
                                        id: group
                                        required property var modelData
                                        readonly property color hue: Theme.hues[modelData.hue % Theme.hues.length]
                                        spacing: 5

                                        Txt {
                                            text: group.modelData.name
                                            font.bold: true
                                            color: group.hue
                                            bottomPadding: 3
                                        }

                                        Repeater {
                                            model: group.modelData.rows
                                            Row {
                                                id: line
                                                required property var modelData
                                                // Many keys are shown as the first and the last.
                                                readonly property bool range: modelData.keys.length > 4
                                                readonly property var keys: range ? [modelData.keys[0], modelData.keys[modelData.keys.length - 1]] : modelData.keys

                                                Item {
                                                    width: 150
                                                    height: 18
                                                    Row {
                                                        spacing: 3
                                                        Repeater {
                                                            model: line.modelData.mods
                                                            Key { required property string modelData; text: modelData; mod: true }
                                                        }
                                                        Repeater {
                                                            model: line.keys
                                                            Row {
                                                                required property string modelData
                                                                required property int index
                                                                spacing: 3
                                                                Txt { visible: line.range && parent.index > 0; height: 18; text: "…"; color: Theme.dim }
                                                                Key { text: parent.modelData; hue: group.hue }
                                                            }
                                                        }
                                                    }
                                                }
                                                Txt {
                                                    width: 220
                                                    height: 18
                                                    text: line.modelData.label
                                                    font.pixelSize: 11
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
