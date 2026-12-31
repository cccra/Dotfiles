pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// How the desktop looks: gaps, corners, borders, shadows, transparency, blur, glass and animations.
// ~/.config/hypr/tweaks.lua applies and saves them for Hyprland, and writes what counts to a
// file that is read here. Theme takes the ones for the bar and its panels from `now`.
Singleton {
    id: root

    readonly property alias now: file
    property bool held: false            // the pointer has hold of the slider for one

    // Change one, by its name below. It shows here straight away, and Hyprland follows.
    function set(name: string, value: var) {
        if (file[name] === value) return;
        file[name] = value;
        _waiting = Object.assign({}, _waiting, { [name]: value });
        if (!sending.running) sending.start();
    }
    function reset() {
        sending.stop();
        _waiting = {};
        _call("reset()");
    }

    // Dragging a slider asks for many changes, so they go together, once in 50 ms.
    property var _waiting: ({})
    Timer {
        id: sending
        interval: 50
        onTriggered: {
            if (caller.running) return restart();
            const changes = Object.keys(root._waiting).map(name => `${name} = ${root._waiting[name]}`);
            root._waiting = {};
            root._call(`set({ ${changes.join(", ")} })`);
        }
    }

    // ── Power saver ──
    // Blur, glass and animations are off in it. Hyprland forgets the mode when its config
    // loads again, which shows in the file, and is then told once more.
    readonly property bool _saving: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property bool _told: file.saver
    on_SavingChanged: telling.restart()
    on_ToldChanged: telling.restart()
    Timer {
        id: telling
        running: true
        interval: 200                    // the mode is not known at once after a start
        onTriggered: {
            if (caller.running || sending.running) return restart();
            if (root._saving !== root._told) root._call(`saver(${root._saving})`);
        }
    }

    // ── What the glass can leave out ──
    // It is costly, so Hyprland is told when there is no need for it: while none of the bar's is in
    // sight on a monitor, none of it over windows, or no panel, and for windows below a bar that
    // slides over them.
    readonly property bool glassy: file.glass && file.glass_ready
    property var _sights: ({})           // what is still to be told, by monitor
    function inSight(monitor: string, any: bool, over: bool, panels: bool) {
        if (!monitor) return;
        _sights[monitor] = `tweaks.in_sight("${monitor}", ${any}, ${over}, ${panels})`;
        if (!looker.running) _tellSights();
    }
    function _tellSights() {
        const calls = Object.values(_sights);
        _sights = {};
        if (calls.length) looker.exec(["hyprctl", "eval", calls.join(" ")]);
    }
    Process {
        id: looker                       // one at a time, so that the last one counts
        onExited: root._tellSights()
    }
    function barSlides(time: int) {
        if (glassy) Quickshell.execDetached(["hyprctl", "eval", `tweaks.bar_slides(${time})`]);
    }

    function _call(what: string) {
        caller.exec(["hyprctl", "eval", "tweaks." + what]);
    }
    Process {
        id: caller
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "ok") console.warn("tweaks:", text.trim());
                if (!sending.running) view.reload();
            }
        }
    }

    FileView {
        id: view
        path: Utils.stateDir + "/tweaks.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        // Until Hyprland has the last change, the file is behind what is shown here.
        onFileChanged: if (!sending.running && !caller.running) reload()

        // What the file holds, and what counts until there is one.
        JsonAdapter {
            id: file
            property int gaps_in: 2                      // between windows, in pixels. 0 while a key has them off
            property int gaps_out: 3                     // around them, the same
            property int rounding: 8                     // of the corners, the same
            property int border_size: 2                  // the same
            property bool shadow: false                  // under windows and panels
            property int shadow_size: 30                 // how far it reaches, in pixels
            property real shadow_strength: 0.35          // how dark it is, up to 1
            property int shadow_drop: 8                  // how much lower it lies, in pixels
            property real active_opacity: 0.93           // the focused window. 1 while a key has it off
            property real inactive_opacity: 0.8          // the others, the same
            property real panel_opacity: 0.9
            property real bar_opacity: 0.7               // the chips on the bar
            property real light_match: 1.6               // the power that opacities get in light
            property bool solid_text: true               // only backgrounds are see-through
            property bool solid_ready: false             // its plugin is loaded
            property real text_contrast: 3               // what the glass keeps text at. 0 is off
            property bool blur: true
            property int blur_size: 8
            property int blur_passes: 2
            property bool glass: true                    // what is behind bends at the edges
            property real lens_bend: 4                   // how much: above 1, they mirror it
            property real lens_reach: 20                 // how far in, in % of the way to the middle
            property real lens_rainbow: 0                // how far apart the colours go, up to 1
            property real shine_top: 0                   // light on the edges from above, up to 1
            property real shine_glow: 0                  // a glow all along them, up to 1
            property real shine_rim: 0                   // a bright line round them, up to 1
            property bool glass_ready: false             // its plugin is loaded
            property bool saver: false                   // power saver mode: no blur, glass and animations
            property bool animations: true
            property real animation_speed: 1             // 2 is twice as fast
            property bool changed: false                 // something differs from the defaults
        }
    }
}
