import QtQuick
import Quickshell.Io
import qs.services
import qs.widgets

// The keybindings, on the focused monitor. They are read from Hyprland each time it
// opens: every bind in hyprland.lua with a description such as "Apps: Browser", under
// the name before the colon. Each group has a colour of its own.
Overlay {
    id: root

    readonly property int columnCount: 3

    // How Hyprland calls the keys, and how they are shown.
    readonly property var modifiers: [
        { bit: 64, name: "Super" },
        { bit: 4, name: "Ctrl" },
        { bit: 8, name: "Alt" },
        { bit: 1, name: "Shift" }
    ]
    readonly property var keyNames: ({
        "return": "Enter",
        "backspace": "Backspace",
        "escape": "Esc",
        "space": "Space",
        "tab": "Tab",
        "minus": "-",
        "equal": "=",
        "comma": ",",
        "period": ".",
        "bracketleft": "[",
        "bracketright": "]",
        "mouse:272": "Left drag",
        "mouse:273": "Right drag",
        "mouse_down": "Scroll",
        "mouse_up": "Scroll"
    })

    name: "keys"
    onOpenChanged: if (open) bindsProcess.running = true

    // ── Reading ──
    // The groups of each column: [[{ name, color, shortcuts: [{ modifiers, keys, label }] }]]
    property var columns: []

    Process {
        id: bindsProcess
        command: ["hyprctl", "-j", "binds"]
        stdout: StdioCollector {
            onStreamFinished: {
                const binds = Utils.parseJson(text);
                if (Array.isArray(binds)) root.columns = root._inColumns(root._inGroups(binds));
            }
        }
    }
    function _inGroups(binds: var): var {
        const groups = [];
        for (const bind of binds) {
            const described = (bind.description || "").match(/^([^:]+): (.+)$/);
            if (!described) continue;
            const [, name, label] = described;
            const held = modifiers.filter(modifier => bind.modmask & modifier.bit).map(modifier => modifier.name);
            const key = keyNames[bind.key.toLowerCase()] || bind.key.replace(/^XF86/, "");

            let group = groups.find(group => group.name === name);
            if (!group) {
                // In the order of hyprland.lua, which gives the colours.
                group = { name: name, color: Theme.hues[groups.length % Theme.hues.length], shortcuts: [] };
                groups.push(group);
            }
            // Keys that do the same share a line.
            const same = group.shortcuts.find(other => other.label === label && other.modifiers.join() === held.join());
            if (!same) group.shortcuts.push({ modifiers: held, keys: [key], label: label });
            else if (!same.keys.includes(key)) same.keys.push(key);
        }
        return groups;
    }
    // The longest group first, each into the shortest column so far.
    function _inColumns(groups: var): var {
        const columns = Array.from({ length: columnCount }, () => ({ lines: 0, groups: [] }));
        for (const group of [...groups].sort((a, b) => b.shortcuts.length - a.shortcuts.length)) {
            const shortest = columns.reduce((a, b) => b.lines < a.lines ? b : a);
            shortest.groups.push(group);
            shortest.lines += group.shortcuts.length + 2;
        }
        return columns.map(column => column.groups);
    }

    // ── The sheet ──
    component Key: Rectangle {
        id: key
        property string text: ""
        property color textColor: Theme.fg

        width: Math.max(height, label.implicitWidth + 10)
        height: 18
        radius: 5
        Txt {
            id: label
            anchors.centerIn: parent
            text: key.text
            font.pixelSize: Theme.fontSmall
            color: key.textColor
        }
    }
    // One line: the keys, and what they do.
    component Shortcut: Row {
        id: shortcut
        required property var modelData
        property color color: Theme.accent
        // Many keys are shown as the first and the last.
        readonly property var keys: modelData.keys
        readonly property bool isRange: keys.length > 4
        readonly property var shownKeys: isRange ? [keys[0], "…", keys[keys.length - 1]] : keys

        Item {
            width: 172
            height: 18
            Row {
                spacing: 3
                Repeater {
                    model: shortcut.modelData.modifiers
                    Key {
                        required property string modelData
                        text: modelData
                        color: Theme.surfaceHi
                    }
                }
                Repeater {
                    model: shortcut.shownKeys
                    Key {
                        required property string modelData
                        readonly property bool dots: shortcut.isRange && modelData === "…"
                        text: modelData
                        textColor: dots ? Theme.dim : shortcut.color
                        color: dots ? "transparent" : Qt.alpha(shortcut.color, 0.2)
                    }
                }
            }
        }
        Txt {
            width: 212
            height: 18
            text: shortcut.modelData.label
            font.pixelSize: 11
        }
    }

    content: Rectangle {
        width: sheet.width + 48
        height: sheet.height + 48
        radius: Theme.radius
        color: Theme.bg
        border.color: Theme.windowBorder
        border.width: Theme.borderWidth

        Row {
            id: sheet
            anchors.centerIn: parent
            spacing: 24

            Repeater {
                model: root.columns
                Column {
                    id: column
                    required property var modelData
                    spacing: 20

                    Repeater {
                        model: column.modelData
                        Column {
                            id: group
                            required property var modelData
                            spacing: 5

                            Txt {
                                text: group.modelData.name
                                font.bold: true
                                color: group.modelData.color
                                bottomPadding: 3
                            }
                            Repeater {
                                model: group.modelData.shortcuts
                                Shortcut { color: group.modelData.color }
                            }
                        }
                    }
                }
            }
        }
    }
}
