pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// The keybindings: every bind in hyprland.lua with a description such as "Apps: Browser",
// under the name before the colon. Each group has a colour of its own. They are read from
// Hyprland, again whenever its config loads.
//
// windows/KeysOverlay.qml has all of them, to search, and windows/HintsCard.qml those that
// can follow on the keys that are held.
Singleton {
    id: root

    // [{ name, color, shortcuts: [{ mask, submap, modifiers, keys, label }] }], in the order of
    // hyprland.lua.
    readonly property var groups: _inGroups(_binds)
    property var _binds: []              // as Hyprland tells them

    // How Hyprland calls the keys, and how they are shown.
    readonly property var modifiers: [
        { bit: 64, name: "Super" },
        { bit: 4, name: "Ctrl" },
        { bit: 8, name: "Alt" },
        { bit: 1, name: "Shift" }
    ]
    readonly property var _keyNames: ({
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

    // The groups with only the shortcuts for which `test` holds, without those left empty.
    function only(test: var): var {
        return groups
            .map(group => Object.assign({}, group, { shortcuts: group.shortcuts.filter(test) }))
            .filter(group => group.shortcuts.length);
    }
    // Whether a word that is searched for names this key. A single letter has to be the whole
    // key, or D would find Period.
    function isKey(key: string, word: string): bool {
        return word.length === 1 ? key.toLowerCase() === word : key.toLowerCase().includes(word);
    }

    // ── Reading ──
    Component.onCompleted: reading.running = true
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded") reading.running = true;
        }
    }
    Process {
        id: reading
        command: ["hyprctl", "-j", "binds"]
        stdout: StdioCollector {
            onStreamFinished: {
                const binds = Utils.parseJson(text);
                if (Array.isArray(binds)) root._binds = binds;
            }
        }
    }
    function _inGroups(binds: var): var {
        const groups = [];
        for (const bind of binds) {
            const described = (bind.description || "").match(/^([^:]+): (.+)$/);
            if (!described) continue;
            const [, name, label] = described;
            const key = _keyNames[bind.key.toLowerCase()] || bind.key.replace(/^XF86/, "");

            let group = groups.find(group => group.name === name);
            if (!group) {
                group = { name: name, color: Theme.hues[groups.length % Theme.hues.length], shortcuts: [] };
                groups.push(group);
            }
            // Keys that do the same share a line.
            const same = group.shortcuts.find(other => other.label === label && other.mask === bind.modmask);
            if (same) {
                if (!same.keys.includes(key)) same.keys.push(key);
                continue;
            }
            group.shortcuts.push({
                mask: bind.modmask,
                submap: bind.submap,
                modifiers: modifiers.filter(modifier => bind.modmask & modifier.bit).map(modifier => modifier.name),
                keys: [key],
                label: label
            });
        }
        return groups;
    }
}
