import QtQuick
import qs.services
import qs.widgets

// The hints at the bottom of the screen: the keys that can follow on the ones that are held, and
// what they do. The foot of the card has the modifiers, those held lit, and which groups each
// leads to. It stays in place while the lines above it change. services/Hints.qml says what is in it.
Rectangle {
    id: root

    property bool shown: false
    property real room: 1200             // the width there is, which it shrinks to fit

    readonly property int most: 4        // columns
    readonly property int padding: 20

    // ── Placing the groups ──
    // As low as they go in the columns there are, each group whole and in the order of
    // hyprland.lua. One that is too long goes over several columns, under one name.
    // Columns are [{ span, groups }].
    readonly property var columns: {
        const groups = Hints.groups;
        for (let height = 4; ; height++) {
            const columns = _within(groups, height);
            if (columns.reduce((sum, column) => sum + column.span, 0) <= most) return columns;
        }
    }
    // In lines: a group has its name and a gap besides its shortcuts.
    function _within(groups: var, height: int): var {
        const columns = [];
        for (const group of groups) {
            const span = Math.ceil(group.shortcuts.length / (height - 2));
            const lines = Math.ceil(group.shortcuts.length / span) + 2;
            const free = columns.find(column => column.span >= span && column.lines + lines <= height);
            if (free) {
                free.groups.push(group);
                free.lines += lines;
            } else {
                columns.push({ span: span, lines: lines, groups: [group] });
            }
        }
        return columns;
    }

    width: Math.ceil(page.width) + 2 * padding
    height: Math.ceil(page.height) + 2 * padding
    radius: Theme.radius
    color: Theme.bg
    border.color: Theme.windowBorder
    border.width: Theme.borderWidth
    clip: true

    visible: opacity > 0
    opacity: shown ? 1 : 0
    scale: Math.min(1, room / width)
    transformOrigin: Item.Bottom
    property real lower: shown ? 0 : 10  // it slides up as it comes
    Behavior on lower { NumberAnimation { duration: Theme.time(180); easing.type: Easing.OutCubic } }
    transform: Translate { y: root.lower }
    Behavior on opacity { NumberAnimation { duration: Theme.time(120) } }
    // From one set to the next while it is there. It opens at its size.
    Behavior on width { enabled: root.opacity === 1; NumberAnimation { duration: Theme.time(160); easing.type: Easing.OutCubic } }
    Behavior on height { enabled: root.opacity === 1; NumberAnimation { duration: Theme.time(160); easing.type: Easing.OutCubic } }

    Column {
        id: page
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.padding
        spacing: 18

        Txt {
            visible: Hints.groups.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            text: "No keys with these"
            color: Theme.dim
        }
        Row {
            id: lines
            visible: Hints.groups.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 32

            Repeater {
                model: root.columns
                Column {
                    id: column
                    required property var modelData
                    property real keysWidth: 0       // of the widest, for the labels to line up
                    spacing: 18

                    Repeater {
                        model: column.modelData.groups
                        Column {
                            id: group
                            required property var modelData
                            spacing: 8

                            Txt {
                                text: group.modelData.name
                                font.bold: true
                                color: group.modelData.color
                            }
                            Grid {
                                flow: Grid.TopToBottom
                                columns: column.modelData.span
                                rows: Math.ceil(group.modelData.shortcuts.length / columns)
                                columnSpacing: 32
                                rowSpacing: 5
                                Repeater {
                                    model: group.modelData.shortcuts
                                    ShortcutLine {
                                        required property var modelData
                                        shortcut: modelData
                                        color: group.modelData.color
                                        showModifiers: false
                                        keysWidth: column.keysWidth
                                        Component.onCompleted: column.keysWidth = Math.max(column.keysWidth, keysNeeded)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── The foot ──
        Rectangle {
            visible: foot.visible
            width: Math.max(lines.visible ? lines.width : 0, foot.width)
            height: 1
            color: Theme.border
        }
        Row {
            id: foot
            visible: Hints.modifiers.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 24

            Repeater {
                model: Hints.modifiers
                Row {
                    id: modifier
                    required property var modelData
                    spacing: 8

                    Key {
                        text: modifier.modelData.name
                        textColor: modifier.modelData.held ? Theme.ink : Theme.fg
                        color: modifier.modelData.held ? Theme.fill : Theme.surfaceHi
                    }
                    Txt {
                        visible: text !== ""
                        height: 18
                        text: modifier.modelData.groups.map(group => group.name).join(", ")
                        font.pixelSize: 11
                        color: Theme.dim
                    }
                }
            }
        }
    }
}
