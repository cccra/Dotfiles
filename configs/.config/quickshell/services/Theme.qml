pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours, sizes and motion: change the look of everything here.
//
// The colours come from ~/.config/theme/palette.sh, light or dark. The `theme` command
// writes them to a file that is read here, and everything fades across when it changes.
// Corners, borders, shadows, transparency and the pace come from Tweaks, as for windows.
Singleton {
    id: root

    readonly property string name: file.name             // "light" or "dark"
    function set(name: string) {
        Quickshell.execDetached([Utils.home + "/.local/bin/theme", name]);
    }

    // ── Colours ──
    component Fade: ColorAnimation { duration: root.time(350); easing.type: Easing.InOutQuad }

    property color bg: Qt.alpha(file.bg, _drawn(Tweaks.now.panel_opacity)); Behavior on bg { Fade {} }   // behind a panel
    property color surface: file.surface;                Behavior on surface { Fade {} }         // a card on it
    property color surfaceHi: file.surfaceHi;            Behavior on surfaceHi { Fade {} }       // a card under the pointer
    property color fg: file.fg;                          Behavior on fg { Fade {} }              // text
    property color dim: file.dim;                        Behavior on dim { Fade {} }             // text that matters less
    property color accent: file.accent;                  Behavior on accent { Fade {} }          // amber text, icons and lines
    property color accentSoft: file.accentSoft;          Behavior on accentSoft { Fade {} }      // behind amber icons and art
    property color accentTrack: file.accentTrack;        Behavior on accentTrack { Fade {} }     // the unfilled part of sliders, meters and gauges, and lit workspaces
    property color second: file.second;                  Behavior on second { Fade {} }          // a second reading beside an amber one
    property color red: file.red;                        Behavior on red { Fade {} }
    property color overRed: file.overRed;                Behavior on overRed { Fade {} }         // text on red
    property color green: file.green;                    Behavior on green { Fade {} }
    property color border: Qt.alpha(file.fg, 0.15);      Behavior on border { Fade {} }          // a thin line
    property color scrim: Qt.alpha(file.bg, 0.7);        Behavior on scrim { Fade {} }           // over the whole screen
    property color chip: Qt.alpha(file.bg, _chipOpacity); Behavior on chip { Fade {} }           // behind a group on the bar
    property color barFade: name === "light" ? "white" : "black"; Behavior on barFade { Fade {} }   // behind the bar over windows
    property color windowBorder: file.windowBorder;      Behavior on windowBorder { Fade {} }    // as Hyprland's, around panels
    readonly property color fill: file.fill              // an amber area, and how far a level reaches
    readonly property color ink: file.ink                // text on it
    readonly property var hues: file.hues                // to tell groups apart, neighbours well distinct

    // Light looks less see-through than dark at the same opacity, so it gets a lower one. This
    // is `drawn` in hypr/tweaks.lua, which does it for windows.
    function _drawn(opacity: real): real {
        return name === "light" ? Math.pow(opacity, Tweaks.now.light_match) : opacity;
    }
    readonly property real _chipOpacity: _drawn(Tweaks.now.bar_opacity)

    FileView {
        path: Utils.home + "/.local/state/theme/quickshell.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()

        // What the file holds, and what counts until there is one.
        JsonAdapter {
            id: file
            property string name: "dark"
            property color bg: "#131111"
            property color surface: "#1d1a19"
            property color surfaceHi: "#2b2624"
            property color fg: "#ccba9a"
            property color dim: "#7a6f5c"
            property color accent: "#ffb64d"
            property color accentSoft: "#4d453c"
            property color accentTrack: "#4d453c"
            property color fill: "#ffb64d"
            property color ink: "#131111"
            property color second: "#90c3d5"
            property color red: "#e78284"
            property color overRed: "#131111"
            property color green: "#a6d189"
            property list<string> hues: ["#e78284", "#d3869b", "#ffb64d", "#90c3d5", "#97dcd3", "#a6d189", "#f28534"]
            property color windowBorder: "#484848"
        }
    }

    // ── Text ──
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
    readonly property int fontSmall: 10                  // secondary text

    // ── Sizes, in pixels ──
    readonly property int borderWidth: Tweaks.now.border_size
    readonly property int radius: Tweaks.now.rounding + borderWidth      // a panel's corners, as those of windows
    readonly property int shadowSize: Tweaks.now.shadow ? Tweaks.now.shadow_size : 0     // how far it reaches past a panel
    readonly property int shadowDrop: Tweaks.now.shadow_drop             // how much lower it lies
    readonly property real shadowStrength: Tweaks.now.shadow_strength
    readonly property int radiusInner: rounded(14)       // the corners of what sits in it
    readonly property int pad: 14                        // between a panel's edge and what is in it
    readonly property int spacing: 10                    // between the parts of a panel
    readonly property int gap: 8                         // between cards or tiles of one group
    readonly property int cardPad: 12                    // inside a card
    readonly property int buttonSize: 28                 // icon buttons, and the lines that hold them
    readonly property int track: 6                       // thickness of meters and the media bar
    readonly property int handle: 20                     // height of the media bar's handle
    readonly property int slider: 28                     // thickness of the sliders in panels
    readonly property int sliderRadius: rounded(9)
    readonly property int launcherWidth: 420             // and of the screen edge that opens it

    // ── The bar ──
    readonly property int barSize: BarMode.vertical ? 30 : 18
    readonly property int barGap: Math.max(2, borderWidth)       // to the screen edge: room for the border of an open panel
    readonly property int barZone: barSize + barGap + 1  // kept clear of windows
    readonly property int chipRadius: rounded(9)
    // Of what is on the bar while it is not in use. Dark text fades sooner than light text, and
    // it gets more solid as the chip behind it gets more see-through.
    readonly property real dimOpacity: 1 - (name === "light" ? 0.25 : 0.5) * Math.min(1, _chipOpacity / 0.7)

    // Corners of this many pixels, and sharper ones along with windows sharper than 8.
    // What is round by its shape, as pills and round buttons are, stays that.
    function rounded(most: int): int {
        return Math.round(most * Math.min(1, Tweaks.now.rounding / 8));
    }

    // ── Motion ──
    // How long something of this many ms takes at the speed in use: 0 while animations are off.
    function time(ms: real): int {
        return Tweaks.now.animations ? Math.round(ms / Tweaks.now.animation_speed) : 0;
    }
    // Material's expressive curves, for widgets/Spring.qml.
    readonly property var spring: [0.38, 1.21, 0.22, 1, 1, 1]
    readonly property var springFast: [0.42, 1.67, 0.21, 0.9, 1, 1]      // for small movements
}
