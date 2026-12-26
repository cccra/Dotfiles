pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Going through a design with somebody who sits at the same screen. The design opens in a
// browser window of its own that covers the screen, without the other tabs. Until the review
// is over no notification shows, the bar stays away, and the night light leaves the colours
// alone. It is over when that window closes, or from the launcher.
Singleton {
    id: root

    readonly property alias on: kept.on
    PersistentProperties {               // outlasts a reload of the shell
        id: kept
        reloadableId: "review"
        property bool on: false
        property string window: ""       // its address, once it is open
        property var before: ({})        // what to go back to
    }

    function start(url: string) {
        if (on) return;
        kept.before = { dnd: Notifs.dnd, hidden: BarMode.hidden, nightlight: Toggles.nightlight.on };
        kept.window = "";
        kept.on = true;
        if (!Notifs.dnd) Notifs.toggleDnd();
        BarMode.hidden = true;
        if (Toggles.nightlight.on) Toggles.toggle("nightlight");
        opening.restart();
        Commands.browserWindow(url);
    }
    function stop() {
        if (!on) return;
        const { dnd, hidden, nightlight } = kept.before;
        kept.on = false;
        opening.stop();
        if (Notifs.dnd !== dnd) Notifs.toggleDnd();
        BarMode.hidden = hidden;
        if (nightlight && !Toggles.nightlight.on) Toggles.toggle("nightlight");
        // The window stays, for writing up what was said.
        if (kept.window) _cover(0);
        kept.window = "";
    }

    // Cover the screen with the window (2), or not (0). The browser is not told, so it keeps its
    // tabs and address bar.
    function _cover(state: int) {
        Hyprland.dispatch(`hl.dsp.window.fullscreen_state({ window = "address:0x${kept.window}", `
                          + `internal = ${state}, client = 0, action = "set" })`);
    }

    // The first window to open is the one, unless the browser takes too long.
    Timer {
        id: opening
        interval: 10000
    }
    Connections {
        target: Hyprland
        enabled: root.on
        function onRawEvent(event) {
            const address = event.data.split(",")[0];
            if (event.name === "openwindow" && opening.running) {
                opening.stop();
                kept.window = address;
                Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${address}" })`);
                root._cover(2);
            } else if (event.name === "closewindow" && address === kept.window) {
                kept.window = "";
                root.stop();
            }
        }
    }
}
