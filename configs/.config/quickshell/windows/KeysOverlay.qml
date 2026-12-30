import QtQuick
import qs.services
import qs.widgets

// All the keybindings, on the focused monitor. HintsCard.qml shows the ones for the keys that
// are held, and services/Keybinds.qml reads them.
//
// Type to search what they do, their groups and their keys: "gaps", "media" or "shift x".
// Every line stays in its place, and those that do not match fade.
Overlay {
    id: root

    readonly property int columnCount: 3

    name: "keys"

    // The groups of each column, as in services/Keybinds.qml.
    readonly property var columns: _inColumns(Keybinds.groups)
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

    // ── Searching ──
    // The words of a search. "Super + D" is the same as "super d".
    function _words(query: string): var {
        return query.toLowerCase().split(/[\s+]+/).filter(word => word);
    }
    function _isModifier(word: string): bool {
        return Keybinds.modifiers.some(modifier => modifier.name.toLowerCase() === word);
    }
    // Whether every word is in the line or in the name of its group. After a modifier, a
    // single letter is only a key.
    function _matches(shortcut: var, groupName: string, words: var): bool {
        const forKeys = words.some(word => _isModifier(word));
        return words.every(word => {
            if (_isModifier(word)) return shortcut.modifiers.some(name => name.toLowerCase() === word);
            if (shortcut.keys.some(key => Keybinds.isKey(key, word))) return true;
            if (forKeys && word.length === 1) return false;
            return shortcut.label.toLowerCase().includes(word) || groupName.toLowerCase().includes(word);
        });
    }

    // ── The sheet ──
    content: Rectangle {
        id: card

        readonly property var words: root._words(field.text)
        readonly property int found: [].concat(...root.columns).reduce((sum, group) =>
            sum + group.shortcuts.filter(shortcut => root._matches(shortcut, group.name, words)).length, 0)

        width: page.width + 48
        height: page.height + 48
        radius: Theme.radius
        color: Theme.bg
        border.color: Theme.windowBorder
        border.width: Theme.borderWidth
        Shadow { z: -1; card: Qt.rect(0, 0, parent.width, parent.height) }

        // Opened again before it had faded, it is still the same one.
        Connections {
            target: root
            function onOpenChanged() { if (root.open) field.clear(); }
        }

        Column {
            id: page
            anchors.centerIn: parent
            spacing: 20

            TextField {
                id: field
                width: sheet.width
                icon: "󰍉"
                placeholder: "Search keybindings"
                Component.onCompleted: takeKeyboard()

                Txt {
                    visible: card.words.length > 0
                    rightPadding: 8
                    text: card.found === 0 ? "No matches" : card.found === 1 ? "1 match" : card.found + " matches"
                    color: Theme.dim
                }
            }
            Row {
                id: sheet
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
                                readonly property bool matches: modelData.shortcuts.some(shortcut =>
                                    root._matches(shortcut, modelData.name, card.words))
                                spacing: 5

                                Txt {
                                    text: group.modelData.name
                                    font.bold: true
                                    color: group.modelData.color
                                    bottomPadding: 3
                                    opacity: group.matches ? 1 : 0.2
                                    Behavior on opacity { NumberAnimation { duration: Theme.time(120) } }
                                }
                                Repeater {
                                    model: group.modelData.shortcuts
                                    ShortcutLine {
                                        required property var modelData
                                        readonly property bool matches: root._matches(modelData, group.modelData.name, card.words)
                                        shortcut: modelData
                                        color: group.modelData.color
                                        keysWidth: 162
                                        labelWidth: 212
                                        words: matches ? card.words : []
                                        opacity: matches ? 1 : 0.2
                                        Behavior on opacity { NumberAnimation { duration: Theme.time(120) } }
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
