pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Brings a window forward after a click on its notification, or on something here that opens in
// it. Hyprland only marks a window that asks for the focus as urgent, as it cannot tell that
// there was a click. This can, so for a moment it gives the focus to the program that was clicked.
Singleton {
    id: root

    property var _names: []              // what the program may be called

    function expect(names: var) {
        _names = names.map(_bare).filter(name => name.length > 2);
        if (_names.length) waiting.restart();
        else waiting.stop();
    }
    // Something opens in this program for certain, so its window need not ask. One that is still
    // to open gets the focus by itself.
    function give(names: var) {
        expect(names);
        const window = Hyprland.toplevels.values.find(_isExpected);
        if (window) _focus(window.address);
    }
    function _focus(address: string) {
        waiting.stop();
        Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${address}" })`);
    }
    Timer {
        id: waiting
        interval: 3000
    }

    // "com.anthropic.Claude", "claude-desktop" and "Claude" are one program.
    function _bare(name: string): string {
        return (name || "").toLowerCase().replace(/\.desktop$/, "").split(".").pop();
    }
    function _isExpected(window: var): bool {
        const known = _bare(window?.wayland?.appId || window?.lastIpcObject?.class);
        return known.length > 2 && _names.some(name => name.includes(known) || known.includes(name));
    }

    Connections {
        target: Hyprland
        enabled: waiting.running
        // Sent each time that a window asks, also when it is urgent already.
        function onRawEvent(event) {
            if (event.name !== "urgent") return;
            const address = event.data;
            if (!root._isExpected(Hyprland.toplevels.values.find(window => window.address === address))) return;
            root._focus(address);
        }
    }
}
