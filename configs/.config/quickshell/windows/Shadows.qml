import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// The drop shadows of the cards in BarWindow.qml, on a window of their own with neither glass nor
// blur. It is on the layer below theirs.
//
// A frame drawn here has the glass above it worked out again, which takes far longer than the
// shadow itself. So a shadow does not move or fade with its card: it is drawn once, at its full
// size, when the card is nearly there, and goes as that starts to close. The window stays, even
// with nothing on it, as making one takes long enough for a panel to falter.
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

    // What it falls from, as in Drawer, or null for none.
    component Of: Shadow {
        required property var shade
        readonly property var _none: ({ card: Qt.rect(0, 0, 0, 0), corner: 0, outline: "" })
        card: (shade || _none).card
        corner: (shade || _none).corner
        outline: (shade || _none).outline
    }

    Repeater {
        model: root.drawers
        Of {
            required property Drawer modelData
            shade: modelData.shade
        }
    }
    // The cards that do not grow out of anything, from when they are nearly there. The hints
    // shrink to fit, towards their foot.
    Of {
        readonly property HintsCard of: root.hintsCard
        shade: of.shown && of.opacity >= 0.8 ? {
            card: Qt.rect(of.x + of.width * (1 - of.scale) / 2, of.y + of.height * (1 - of.scale), of.width * of.scale, of.height * of.scale),
            corner: of.radius * of.scale,
            outline: ""
        } : null
    }
    Of {
        readonly property OsdCard of: root.osdCard
        shade: of.shown && of.opacity >= 0.8 ? { card: Qt.rect(of.x, of.y, of.width, of.height), corner: of.radius, outline: "" } : null
    }
}
