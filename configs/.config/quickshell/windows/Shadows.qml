import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// The drop shadows of what is on the windows in BarWindow.qml, on one of their own with neither
// glass nor blur. It is on the layer below theirs, and there only while it has something to show.
PanelWindow {
    id: root

    required property var drawers        // panels and notifications
    required property HintsCard hintsCard
    required property OsdCard osdCard

    visible: hintsCard.visible || osdCard.visible || drawers.some(drawer => drawer.open || drawer.progress > 0)
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell-shadow"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}                      // clicks pass through

    Repeater {
        model: root.drawers
        Shadow {
            required property Drawer modelData
            card: modelData.silhouette
            corner: modelData.edges.turn
            outline: modelData.outline
            opacity: Math.min(1, modelData.progress * 2)
        }
    }
    // The cards that do not grow out of anything.
    component Below: Shadow {
        id: below
        required property Rectangle of
        property real lower: 0           // how far it has slid down
        property real pivot: 0.5         // what stays in place as it scales: 0 is its top, 1 its bottom
        card: Qt.rect(of.x, of.y + lower, of.width, of.height)
        corner: of.radius
        opacity: of.opacity
        transform: Scale {
            origin.x: below.of.x + below.of.width / 2 - below.x
            origin.y: below.of.y + below.of.height * below.pivot + below.lower - below.y
            xScale: below.of.scale
            yScale: below.of.scale
        }
    }
    Below { of: root.hintsCard; lower: root.hintsCard.lower; pivot: 1 }
    Below { of: root.osdCard }
}
