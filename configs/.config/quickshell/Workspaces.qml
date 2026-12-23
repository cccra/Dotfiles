import QtQuick
import Quickshell
import Quickshell.Hyprland

// This monitor's workspaces: a tile each, with the number and a glyph per window.
// The tile on show is tinted, and filled where the keyboard is.
BarChip {
    id: root

    required property HyprlandMonitor monitor
    padding: 2
    spacing: Mode.vertical ? 3 : 4

    // First match on the window's class; the last entry catches the rest.
    readonly property var glyphs: [
        [/^(kitty|alacritty|foot|ghostty|st-256color)$/i, "󰆍"],
        [/^zen/i, "󰗝"],
        [/^(firefox|librewolf)/i, "󰈹"],
        [/chromium|chrome|brave/i, "󰊯"],
        [/thunderbird/i, "󰇮"],
        [/^spotify$/i, "󰓇"],
        [/^slack$/i, "󰒱"],
        [/^(discord|vesktop)$/i, "󰙯"],
        [/^(logseq|obsidian)$/i, "󰠮"],
        [/claude/i, "󰚩"],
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
    function glyph(window) {
        const cls = window.wayland ? window.wayland.appId : window.lastIpcObject.class || "";
        return glyphs.find(g => g[0].test(cls))[1];
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property int turned: 0
        onWheel: e => {
            turned += e.angleDelta.y;
            while (Math.abs(turned) >= 120) {
                const step = Math.sign(turned);
                turned -= step * 120;
                Hyprland.dispatch('hl.dsp.focus({ workspace = "e' + (step > 0 ? "-1" : "+1") + '" })');
            }
        }
    }

    Repeater {
        model: ScriptModel {
            values: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === root.monitor)
        }
        Rectangle {
            id: tile
            required property HyprlandWorkspace modelData
            readonly property var windows: modelData.toplevels.values
            readonly property bool lit: modelData.active || mouse.containsMouse
            readonly property color ink: modelData.urgent ? Theme.overRed
                                       : modelData.focused ? Theme.ink : mouse.containsMouse ? Theme.accent
                                       : windows.length ? Theme.fg : Theme.dim

            implicitWidth: Mode.vertical ? Theme.barSize - 4 : strip.implicitWidth + 8
            implicitHeight: Mode.vertical ? strip.implicitHeight + 6 : Theme.barSize - 4
            radius: 7
            // Fades from its own colour at no opacity: "transparent" is black, which shows as grey.
            color: modelData.urgent ? Theme.red : modelData.focused ? Theme.fill : Qt.alpha(Theme.tile, lit ? Theme.tile.a : 0)
            Behavior on color { ColorAnimation { duration: 200 } }

            Strip {
                id: strip
                anchors.centerIn: parent
                spacing: Mode.vertical ? 1 : 5
                BarText {
                    text: tile.modelData.name
                    color: tile.ink
                    font.bold: tile.modelData.focused
                }
                Repeater {
                    model: tile.windows
                    BarText {
                        required property var modelData
                        text: root.glyph(modelData)
                        color: tile.ink
                        font.pixelSize: 11
                    }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                anchors.margins: -2
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(["hyprctl", "eval", "swipe_to(" + tile.modelData.id + ")"])
            }
        }
    }
}
