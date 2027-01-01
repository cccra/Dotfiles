import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.widgets

// This monitor's workspaces: a tile each, with the number and an icon per window. The
// icons fold away while there is no room for them.
BarChip {
    id: root

    // ── Icons ──
    // The first line that matches the class of a window counts, and the last one matches
    // everything. `hyprctl clients` prints the classes, and nerdfonts.com has the icons.
    // Between the slashes, ^ is the start of the class, $ its end and | stands for "or".
    // A terminal program opened by a key, the bar or the launcher has the class kitty-<program>.
    readonly property var icons: [
        [/^kitty-lf$/i, "󰉋"],
        [/^kitty-impala$/i, "󰤨"],
        [/^kitty-wiremix$/i, "󰕾"],
        [/^kitty-bluetoothctl$/i, "󰂯"],
        [/^kitty-htop$/i, "󰍛"],
        [/^kitty-n?vim$/i, ""],
        [/^kitty-i?khal$/i, "󰃭"],
        [/^(kitty.*|alacritty|foot|ghostty|st-256color)$/i, "󰆍"],
        [/^zen/i, "󰗝"],
        [/^(firefox|librewolf)/i, "󰈹"],
        [/chromium|chrome|brave/i, "󰊯"],
        [/thunderbird-calendar/i, "󰃭"],
        [/thunderbird-tasks|planify/i, "󰄲"],
        [/thunderbird/i, "󰇮"],
        [/^spotify$/i, "󰓇"],
        [/^slack$/i, "󰒱"],
        [/^(discord|vesktop)$/i, "󰙯"],
        [/^(logseq|obsidian)$/i, "󰠮"],
        [/whatsie|whatsapp/i, "󰖣"],
        [/claude/i, claudeMark],
        [/^(code|codium|cursor)/i, "󰨞"],
        [/^(mpv|vlc)$/i, "󰐌"],
        [/^(nsxiv|imv|feh)$/i, "󰋩"],
        [/zathura$/i, "󰈦"],
        [/^(caja|thunar|pcmanfm|nemo|org\.gnome\.nautilus)$/i, "󰉋"],
        [/^steam$/i, "󰓓"],
        [/^(gimp|inkscape|krita)|inkscape$/i, "󰏘"],
        [/^libreoffice/i, "󰈙"],
        [/^/, "󰖯"]
    ]
    // The font lacks this one, so it is drawn: an outline in a square of 58 units, in the
    // notation of an SVG path.
    readonly property string claudeMark: "M56.1 32.7A2.4 2.4 0 0 1 55.2 37.4L38.3 34.4L51.4 45.5A2 2 0 0 1 48.9 48.5L38.5 39.7L44.6 49.7A2.6 2.6 0 0 1 40.2 52.4L32.2 39.4L29.8 56A2.2 2.2 0 0 1 25.5 55.4L28 38.1L16.9 52.9A2.1 2.1 0 0 1 13.5 50.3L24.1 36.1L9.6 45.2A2.4 2.4 0 0 1 7.1 41.1L22.3 31.6L1.8 30.7A1.9 1.9 0 0 1 2 26.9L22.9 27.9L5.5 16.3A2.8 2.8 0 0 1 8.5 11.7L22.7 21L13.8 4.7A2.9 2.9 0 0 1 19 1.9L28.9 20.3L31.5 3.1A2.5 2.5 0 0 1 36.5 3.9L34 20L45.1 8A3 3 0 0 1 49.5 12.1L36.7 26L55.1 22.6A2.4 2.4 0 0 1 55.9 27.4L41.2 30.1Z"

    function iconFor(window: HyprlandToplevel): string {
        return _iconOf(window.wayland ? window.wayland.appId : window.lastIpcObject.class || "");
    }
    function _iconOf(name: string): string {
        // The page to start the day with, as an app.
        if (name && name === Commands.appOf(Daily.page)?.id) return "󰝖";
        return icons.find(([pattern]) => pattern.test(name))[1];
    }

    // ── Room ──
    property real room: Infinity         // the most it can take along the bar now
    property real roomPending: 0         // how much of that is about to go

    // Its length without the icons, and what they add, whether they show or not.
    readonly property var _lengths: {
        let bare = 2 * padding + spacing * Math.max(0, tiles.count - 1);
        let icons = 0;
        for (let i = 0; i < tiles.count; i++) {
            const tile = tiles.itemAt(i);
            if (!tile) continue;
            bare += tile.bareLength;
            icons += tile.iconsLength;
        }
        return { bare: bare, icons: icons };
    }
    readonly property real fullLength: _lengths.bare + _lengths.icons
    readonly property bool _fits: fullLength <= room - roomPending
    property real _unfolded: _fits ? 1 : 0
    readonly property bool folding: _unfolded !== (_fits ? 1 : 0)
    Behavior on _unfolded {
        enabled: root.bar.inSight
        NumberAnimation { duration: Theme.time(200); easing.type: Easing.OutCubic }
    }
    // How much of the icons shows, 0 to 1. On the way it is never more than fits.
    readonly property real iconsShown: _lengths.icons === 0 ? 1
        : Math.max(0, Math.min(_unfolded, (room - _lengths.bare) / _lengths.icons))

    // ── Tiles ──
    padding: 2
    spacing: bar.tight ? 3 : 4
    lit: true                            // the tiles dim by themselves

    Repeater {
        id: tiles
        model: ScriptModel {
            // Those below 1 are special ones, such as a scratchpad.
            values: Hyprland.workspaces.values
                .filter(workspace => workspace.id > 0 && workspace.monitor === root.bar.monitor)
        }
        WorkspaceTile {
            tight: root.bar.tight
            bright: !root.bar.dims || root.hovered
            iconsShown: root.iconsShown
            iconFor: root.iconFor
        }
    }

    WheelNotches { id: notches }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const steps = notches.take(event);
            if (!steps) return;
            // "e-1" is the one before among those that have windows.
            const target = "e" + (steps > 0 ? "-" : "+") + Math.abs(steps);
            Hyprland.dispatch(`hl.dsp.focus({ workspace = "${target}" })`);
        }
    }
}
