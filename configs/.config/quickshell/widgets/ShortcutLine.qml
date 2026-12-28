import QtQuick
import qs.services

// One of the keybindings in services/Keybinds.qml: its keys, and what it does.
Row {
    id: root

    required property var shortcut
    property color color: Theme.accent   // of its group
    property bool showModifiers: true
    // As wide as they need to be, unless they have to line up with others.
    readonly property real keysNeeded: keys.implicitWidth
    property real keysWidth: keysNeeded
    property real labelWidth: label.implicitWidth
    property var words: []               // of a search, to be lit in it

    // Many keys are shown as the first and the last.
    readonly property var _keys: shortcut.keys
    readonly property bool _isRange: _keys.length > 4
    readonly property var _shownKeys: _isRange ? [_keys[0], "…", _keys[_keys.length - 1]] : _keys

    // The text as markup, with the words in it in bold and in the colour.
    function _marked(text: string): string {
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

    spacing: 10

    Item {
        width: root.keysWidth
        height: 18
        Row {
            id: keys
            spacing: 3
            Repeater {
                model: root.showModifiers ? root.shortcut.modifiers : []
                Key {
                    required property string modelData
                    readonly property bool found: root.words.includes(modelData.toLowerCase())
                    text: modelData
                    textColor: found ? Theme.overRed : Theme.fg
                    color: found ? root.color : Theme.surfaceHi
                }
            }
            Repeater {
                model: root._shownKeys
                Key {
                    required property string modelData
                    readonly property bool dots: root._isRange && modelData === "…"
                    readonly property bool found: !dots && root.words.some(word => Keybinds.isKey(modelData, word))
                    text: modelData
                    textColor: dots ? Theme.dim : found ? Theme.overRed : root.color
                    color: dots ? "transparent" : found ? root.color : Qt.alpha(root.color, 0.2)
                }
            }
        }
    }
    Txt {
        id: label
        width: root.labelWidth
        height: 18
        textFormat: Text.StyledText
        text: root._marked(root.shortcut.label)
        font.pixelSize: 11
    }
}
