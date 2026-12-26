import QtQuick
import Quickshell.Io
import qs.services
import qs.widgets

// The keybindings, on the focused monitor. They are read from Hyprland each time it
// opens: every bind in hyprland.lua with a description such as "Apps: Browser", under
// the name before the colon. Each group has a colour of its own.
//
// Type to search what they do, their groups and their keys: "gaps", "media" or "shift x".
// Every line stays in its place, and those that do not match fade.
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

    // ── Searching ──
    // The words of a search. "Super + D" is the same as "super d".
    function _words(query: string): var {
        return query.toLowerCase().split(/[\s+]+/).filter(word => word);
    }
    function _isModifier(word: string): bool {
        return modifiers.some(modifier => modifier.name.toLowerCase() === word);
    }
    // A single letter has to be the whole key, or D would find Period.
    function _isKey(key: string, word: string): bool {
        return word.length === 1 ? key.toLowerCase() === word : key.toLowerCase().includes(word);
    }
    // Whether every word is in the line or in the name of its group. After a modifier, a
    // single letter is only a key.
    function _matches(shortcut: var, groupName: string, words: var): bool {
        const forKeys = words.some(word => _isModifier(word));
        return words.every(word => {
            if (_isModifier(word)) return shortcut.modifiers.some(name => name.toLowerCase() === word);
            if (shortcut.keys.some(key => _isKey(key, word))) return true;
            if (forKeys && word.length === 1) return false;
            return shortcut.label.toLowerCase().includes(word) || groupName.toLowerCase().includes(word);
        });
    }
    // The text as markup, with the words in it in bold and in the colour.
    function _marked(text: string, words: var, color: color): string {
        const lower = text.toLowerCase();
        const marks = Array(text.length).fill(false);
        for (const word of words)
            for (let at = lower.indexOf(word); at >= 0; at = lower.indexOf(word, at + 1))
                marks.fill(true, at, at + word.length);
        return Array.from(text, (letter, at) => {
            const start = marks[at] && !marks[at - 1] ? `<b><font color="${color}">` : "";
            const end = marks[at] && !marks[at + 1] ? "</font></b>" : "";
            return start + letter.replace("&", "&amp;").replace("<", "&lt;") + end;
        }).join("");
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
        property var words: []           // of the search
        property bool matches: true
        // Many keys are shown as the first and the last.
        readonly property var keys: modelData.keys
        readonly property bool isRange: keys.length > 4
        readonly property var shownKeys: isRange ? [keys[0], "…", keys[keys.length - 1]] : keys

        opacity: matches ? 1 : 0.2
        Behavior on opacity { NumberAnimation { duration: Theme.time(120) } }

        Item {
            width: 172
            height: 18
            Row {
                spacing: 3
                Repeater {
                    model: shortcut.modelData.modifiers
                    Key {
                        required property string modelData
                        readonly property bool found: shortcut.matches && shortcut.words.includes(modelData.toLowerCase())
                        text: modelData
                        textColor: found ? Theme.overRed : Theme.fg
                        color: found ? shortcut.color : Theme.surfaceHi
                    }
                }
                Repeater {
                    model: shortcut.shownKeys
                    Key {
                        required property string modelData
                        readonly property bool dots: shortcut.isRange && modelData === "…"
                        readonly property bool found: !dots && shortcut.matches && shortcut.words.some(word => root._isKey(modelData, word))
                        text: modelData
                        textColor: dots ? Theme.dim : found ? Theme.overRed : shortcut.color
                        color: dots ? "transparent" : found ? shortcut.color : Qt.alpha(shortcut.color, 0.2)
                    }
                }
            }
        }
        Txt {
            width: 212
            height: 18
            textFormat: Text.StyledText
            text: root._marked(shortcut.modelData.label, shortcut.matches ? shortcut.words : [], shortcut.color)
            font.pixelSize: 11
        }
    }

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
                                    Shortcut {
                                        color: group.modelData.color
                                        words: card.words
                                        matches: root._matches(modelData, group.modelData.name, card.words)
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
