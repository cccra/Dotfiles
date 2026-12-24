import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import qs.services

// This monitor's workspaces: a tile each, with the number and a glyph per window.
// The tile on show is tinted, and filled where the keyboard is. The glyphs fold away
// while there is no room for them.
BarChip {
    id: root

    required property HyprlandMonitor monitor
    padding: 2
    lit: true                            // the tiles dim by themselves
    readonly property bool bright: !dims || hovered
    spacing: BarMode.vertical ? 3 : 4

    property real room: Infinity         // the most it can take along the bar now
    property real pending: 0             // how much of that is about to go
    // Its length without the glyphs, and what they add, whether they show or not.
    readonly property var lengths: {
        let bare = 2 * padding + spacing * Math.max(0, tiles.count - 1), glyphs = 0;
        for (let i = 0; i < tiles.count; i++) {
            const tile = tiles.itemAt(i);
            if (!tile) continue;
            bare += tile.bare;
            glyphs += tile.glyphs;
        }
        return { bare: bare, glyphs: glyphs };
    }
    readonly property bool roomy: lengths.bare + lengths.glyphs <= room - pending
    property real unfolded: roomy ? 1 : 0
    Behavior on unfolded { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    // How much of the glyphs shows, 0..1: on the way, never more than fits.
    readonly property real shown: lengths.glyphs > 0
        ? Math.max(0, Math.min(unfolded, (room - lengths.bare) / lengths.glyphs)) : 1

    // Claude's mark, which the font lacks: an outline in a square of 58 units.
    readonly property string claude: "M56.1 32.7A2.4 2.4 0 0 1 55.2 37.4L38.3 34.4L51.4 45.5A2 2 0 0 1 48.9 48.5L38.5 39.7L44.6 49.7A2.6 2.6 0 0 1 40.2 52.4L32.2 39.4L29.8 56A2.2 2.2 0 0 1 25.5 55.4L28 38.1L16.9 52.9A2.1 2.1 0 0 1 13.5 50.3L24.1 36.1L9.6 45.2A2.4 2.4 0 0 1 7.1 41.1L22.3 31.6L1.8 30.7A1.9 1.9 0 0 1 2 26.9L22.9 27.9L5.5 16.3A2.8 2.8 0 0 1 8.5 11.7L22.7 21L13.8 4.7A2.9 2.9 0 0 1 19 1.9L28.9 20.3L31.5 3.1A2.5 2.5 0 0 1 36.5 3.9L34 20L45.1 8A3 3 0 0 1 49.5 12.1L36.7 26L55.1 22.6A2.4 2.4 0 0 1 55.9 27.4L41.2 30.1Z"

    // First match on the window's class; the last entry catches the rest. A glyph
    // is a character of the font, or an outline like the one above.
    readonly property var glyphs: [
        [/^(kitty|alacritty|foot|ghostty|st-256color)$/i, "󰆍"],
        [/^zen/i, "󰗝"],
        [/^(firefox|librewolf)/i, "󰈹"],
        [/chromium|chrome|brave/i, "󰊯"],
        [/thunderbird-calendar/i, "󰃭"], [/thunderbird-tasks|planify/i, "󰄲"], [/thunderbird/i, "󰇮"],
        [/^spotify$/i, "󰓇"],
        [/^slack$/i, "󰒱"],
        [/^(discord|vesktop)$/i, "󰙯"],
        [/^(logseq|obsidian)$/i, "󰠮"],
        [/whatsie|whatsapp/i, "󰖣"],
        [/claude/i, claude],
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
        id: tiles
        model: ScriptModel {
            values: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === root.monitor)
        }
        Rectangle {
            id: tile
            required property HyprlandWorkspace modelData
            readonly property var windows: modelData.toplevels.values
            readonly property bool lit: modelData.active || mouse.containsMouse
            // Unless the chip is bright all are dimmed: the one on show in its fill,
            // which keeps its text readable, and the rest in their text.
            property real strength: lit || modelData.urgent || root.bright ? 1 : Theme.dimOpacity
            Behavior on strength { NumberAnimation { duration: 200 } }
            readonly property color ink: modelData.urgent ? Theme.overRed
                                       : modelData.focused ? Theme.ink : mouse.containsMouse ? Theme.accent
                                       : windows.length ? Theme.fg : Theme.dim

            readonly property real bare: BarMode.vertical ? number.implicitHeight + 6 : number.implicitWidth + 8
            readonly property real glyphs: !windows.length ? 0
                : BarMode.vertical ? icons.implicitHeight + icons.spacing : icons.implicitWidth + icons.spacing

            implicitWidth: BarMode.vertical ? Theme.barSize - 4 : bare + glyphs * root.shown
            implicitHeight: BarMode.vertical ? bare + glyphs * root.shown : Theme.barSize - 4
            radius: 7
            // Fades from its own colour at no opacity: "transparent" is black, which shows as grey.
            color: modelData.urgent ? Theme.red : modelData.focused ? Qt.alpha(Theme.fill, root.bright ? 1 : Theme.dimOpacity) : Qt.alpha(Theme.accentSoft, lit ? Theme.accentSoft.a : 0)
            Behavior on color { ColorAnimation { duration: 200 } }

            BarText {
                id: number
                x: BarMode.vertical ? Math.round((tile.width - width) / 2) : 4
                y: BarMode.vertical ? 3 : Math.round((tile.height - height) / 2)
                opacity: tile.strength
                text: tile.modelData.name
                color: tile.ink
                font.bold: tile.modelData.focused
            }
            // Folds up against the number.
            Item {
                x: BarMode.vertical ? 0 : number.x + number.width
                y: BarMode.vertical ? number.y + number.height : 0
                width: BarMode.vertical ? tile.width : tile.glyphs * root.shown
                height: BarMode.vertical ? tile.glyphs * root.shown : tile.height
                visible: root.shown > 0
                opacity: root.shown * tile.strength
                clip: true
                BarStrip {
                    id: icons
                    x: BarMode.vertical ? Math.round((tile.width - width) / 2) : spacing
                    y: BarMode.vertical ? spacing : Math.round((tile.height - height) / 2)
                    spacing: BarMode.vertical ? 1 : 5
                    Repeater {
                        model: tile.windows
                        Item {
                            id: win
                            required property var modelData
                            readonly property string glyph: root.glyph(modelData)
                            readonly property bool drawn: glyph.startsWith("M")
                            implicitWidth: drawn ? 10 : letter.implicitWidth
                            implicitHeight: letter.implicitHeight    // a line of text, for an outline too
                            BarText {
                                id: letter
                                visible: !win.drawn
                                text: win.drawn ? "" : win.glyph
                                color: tile.ink
                                font.pixelSize: 11
                            }
                            Shape {
                                anchors.centerIn: parent
                                width: 10
                                height: 10
                                visible: win.drawn
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    scale: Qt.size(10 / 58, 10 / 58)
                                    fillColor: letter.color
                                    strokeWidth: -1
                                    PathSvg { path: win.drawn ? win.glyph : "" }
                                }
                            }
                        }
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
