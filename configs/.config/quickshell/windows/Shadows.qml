import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// The drop shadows of the cards in BarWindow.qml, on a window of their own with neither glass nor
// blur. It is on the layer below theirs.
//
// A frame drawn here has the glass above it worked out again, which takes far longer than the
// shadow itself. So on the way in a shadow does not move or fade with its card: it is drawn once,
// at its full size, when the card is nearly there. On the way out it goes with the card and fades,
// as the same picture, only squeezed. The window stays, even with nothing on it, as making one
// takes long enough for a panel to falter.
PanelWindow {
    id: root

    required property var drawers        // panels and notifications
    required property HintsCard hintsCard
    required property OsdCard osdCard

    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell-shadow"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}                      // clicks pass through

    // What it falls from, as in Drawer, or null for none, and where that is now.
    component Of: Shadow {
        id: it
        required property var shade
        property rect now: card
        readonly property var _none: ({ card: Qt.rect(0, 0, 0, 0), corner: 0, outline: "" })
        card: (shade || _none).card
        corner: (shade || _none).corner
        outline: (shade || _none).outline
        transform: [
            Scale {
                origin { x: it.card.x - it.x; y: it.card.y - it.y }
                xScale: it.card.width > 0 ? it.now.width / it.card.width : 1
                yScale: it.card.height > 0 ? it.now.height / it.card.height : 1
            },
            Translate { x: it.now.x - it.card.x; y: it.now.y - it.card.y }
        ]
    }

    Repeater {
        model: root.drawers
        Of {
            required property Drawer modelData
            shade: modelData.shade
            now: modelData.shadeNow
            opacity: modelData.shadeLeft
        }
    }
    // The cards that do not grow out of anything, from when they are nearly there. The hints
    // shrink to fit, towards their foot.
    Of {
        readonly property HintsCard of: root.hintsCard
        now: Qt.rect(card.x, card.y + (of.shown ? 0 : of.lower), card.width, card.height)
        opacity: of.shown ? 1 : of.opacity
        shade: of.opacity >= (of.shown ? 0.8 : 0.01) ? {
            card: Qt.rect(of.x + of.width * (1 - of.scale) / 2, of.y + of.height * (1 - of.scale), of.width * of.scale, of.height * of.scale),
            corner: of.radius * of.scale,
            outline: ""
        } : null
    }
    Of {
        readonly property OsdCard of: root.osdCard
        readonly property real size: of.shown ? 1 : of.scale
        now: Qt.rect(card.x + card.width * (1 - size) / 2, card.y + card.height * (1 - size) / 2, card.width * size, card.height * size)
        opacity: of.shown ? 1 : of.opacity
        shade: of.opacity >= (of.shown ? 0.8 : 0.01) ? { card: Qt.rect(of.x, of.y, of.width, of.height), corner: of.radius, outline: "" } : null
    }
}
