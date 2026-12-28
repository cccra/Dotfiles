pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The brightness of the screen, from 0 to 1.
Singleton {
    id: root

    readonly property string folder: "/sys/class/backlight/intel_backlight"

    property real value: 0
    property real _highest: 1            // what the file says at full brightness

    readonly property int _lowest: 2     // and at the lowest that the keys go to

    // It was asked to go up (1) or down (-1) from where it can't. `held` is
    // whether that goes on from the last time, as while a key is held or a wheel turns.
    signal pushed(direction: int, held: bool)

    // Dragging a slider asks for many changes, so brightnessctl runs once in 60 ms.
    // It stays above 0, where the screen would be black.
    function set(brightness: real) {
        value = Math.max(0.01, brightness);
        if (!applying.running) applying.start();
    }
    Timer {
        id: applying
        interval: 60
        onTriggered: Commands.run("brightnessctl -q set " + Math.max(1, Math.round(root.value * 100)) + "%")
    }

    // Turn it up by a number of steps, or down when that is below 0.
    function step(steps: int, held: bool) {
        if (steps > 0 ? value >= 1 : value * _highest <= _lowest) {
            pushed(Math.sign(steps), held);
            return;
        }
        const percent = 5 * Math.abs(steps);
        Commands.run(steps > 0 ? "brightnessctl -q set " + percent + "%+" : "brightnessctl -q -n" + _lowest + " set " + percent + "%-");
    }

    FileView {
        id: file
        path: root.folder + "/brightness"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.value = Number(text()) / root._highest
    }
    FileView {
        path: root.folder + "/max_brightness"
        onLoaded: {
            root._highest = Number(text()) || 1;
            file.reload();
        }
    }
    // Not every change is noticed, so read it while its slider shows.
    Timer {
        running: Panels.active === "quick"
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: file.reload()
    }
}
