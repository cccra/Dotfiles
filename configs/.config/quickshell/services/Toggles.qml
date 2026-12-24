pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The night light and Bluetooth: whether they are on, and switching them.
// scripts/toggle.sh does the work.
Singleton {
    id: root

    readonly property var nightlight: _states.nightlight
    readonly property var bluetooth: _states.bluetooth
    // Each has { on, icon, tip }. The icons are the ones shown before the first check.
    property var _states: ({
        nightlight: { on: false, icon: "󰖙", tip: "" },
        bluetooth: { on: false, icon: "󰂲", tip: "" }
    })

    function toggle(name: string) {
        if (toggleProcess.running || !_states[name]) return;
        // It shows straight away, and the check that follows confirms it.
        const old = _states[name];
        _update({ [name]: { on: !old.on, icon: old.icon, tip: old.tip } });
        toggleProcess.command = [Utils.scripts + "/toggle.sh", name, "toggle"];
        toggleProcess.running = true;
    }
    Process {
        id: toggleProcess
        onExited: root._read()
    }

    // ── Checks ──
    // Other programs can switch them too, so they are checked now and then. What shows
    // them also asks for a check as it appears, and every few seconds until it goes.
    property real _checked: 0            // when, in ms
    function check() {
        if (Date.now() - _checked > 2000) _read();
    }
    Timer {
        running: true
        interval: 120000
        repeat: true
        triggeredOnStart: true
        onTriggered: root._read()
    }

    function _read() {
        _checked = Date.now();
        if (!readProcess.running) readProcess.running = true;
    }
    Process {
        id: readProcess
        // Prints a line for each: its name, "=", and its state as JSON.
        command: ["sh", "-c", "for name in nightlight bluetooth; do printf '%s=' $name; timeout 5 "
                              + Utils.scripts + "/toggle.sh $name || echo; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const read = {};
                for (const line of text.trim().split("\n")) {
                    const split = line.indexOf("=");
                    const state = Utils.parseJson(line.slice(split + 1));
                    if (!state.class) continue;              // no answer: keep what is known
                    read[line.slice(0, split)] = { on: state.class !== "off", icon: state.text, tip: state.tooltip };
                }
                root._update(read);
            }
        }
    }
    function _update(changes: var) {
        _states = Object.assign({}, _states, changes);
    }
}
