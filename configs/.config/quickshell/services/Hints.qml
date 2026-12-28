pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// What the next key can do: while Super is held, the keybindings with it, and with Shift or Alt
// held too only the ones that have those. In a submap, such as the resize mode, its keys, until
// it is left. hypr/hints.lua says what is held, and windows/HintsCard.qml draws them.
Singleton {
    id: root

    // The launcher and what covers the screen take the keys themselves.
    readonly property bool shown: (_held > 0 || submap !== "") && !Panels.overlay && Panels.active !== "launcher"
    property ShellScreen screen: null
    onShownChanged: if (shown) screen = Panels.focusedScreen()

    property int _held: 0                // the modifiers, as a sum of their bits, or 0 to show none
    property string submap: ""
    // The same, but as they were last shown, for the card to keep as it fades.
    property int mask: 64
    property string mode: ""
    function _settle() {
        if (_held === 0 && submap === "") return;
        if (_held > 0) mask = _held;
        mode = submap;
    }

    // The groups that go with these.
    readonly property var groups: _of(mask)
    function _of(mask: int): var {
        return Keybinds.only(shortcut => shortcut.submap === mode && (mode !== "" || shortcut.mask === mask));
    }
    // The modifiers: Super, those that lead to more with it, and any other that is held.
    // `groups` are what each leads to, whatever else is held.
    readonly property var modifiers: mode !== "" ? [] : Keybinds.modifiers
        .map(modifier => ({
            name: modifier.name,
            held: (mask & modifier.bit) > 0,
            groups: modifier.bit === 64 ? [] : _of(64 | modifier.bit)
        }))
        .filter(modifier => modifier.held || modifier.groups.length)

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "custom" && event.data.startsWith("hints:")) root._held = Number(event.data.slice(6));
            else if (event.name === "submap") root.submap = event.data;
            else if (event.name === "configreloaded") root._held = 0;
            else return;
            root._settle();
        }
    }
}
