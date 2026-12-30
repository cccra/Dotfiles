import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// The drop shadows of the cards in BarWindow.qml. Each is on a window of its own, with neither
// glass nor blur, on the layer below theirs.
//
// A frame drawn there has the glass above it worked out again, which takes far longer than the
// shadow itself. So a shadow waits until its card is in place, and is then drawn once. Hyprland
// fades it in, and out again as soon as the card starts to close.
Scope {
    id: root

    required property ShellScreen screen
    required property var drawers        // panels and notifications
    required property HintsCard hintsCard
    required property OsdCard osdCard

    component Below: PanelWindow {
        id: below
        required property bool rested    // the card is in place
        required property rect card
        required property real corner
        property string outline: ""

        screen: root.screen
        visible: rested
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-shadow"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}                  // clicks pass through

        // It follows its card only while that is in place, and keeps its shape while it fades out.
        property var _kept: ({ card: Qt.rect(0, 0, 0, 0), corner: 0, outline: "" })
        Binding on _kept {
            when: below.rested
            value: ({ card: below.card, corner: below.corner, outline: below.outline })
            restoreMode: Binding.RestoreNone
        }
        Shadow {
            card: below._kept.card
            corner: below._kept.corner
            outline: below._kept.outline
        }
    }

    Variants {
        model: root.drawers
        Below {
            required property Drawer modelData
            rested: modelData.rested
            card: modelData.silhouette
            corner: modelData.edges.turn
            outline: modelData.outline
        }
    }
    // The cards that do not grow out of anything. The hints shrink to fit, towards their foot.
    Below {
        readonly property HintsCard of: root.hintsCard
        rested: of.shown && of.opacity === 1 && of.lower === 0
        card: Qt.rect(of.x + of.width * (1 - of.scale) / 2, of.y + of.height * (1 - of.scale), of.width * of.scale, of.height * of.scale)
        corner: of.radius * of.scale
    }
    Below {
        readonly property OsdCard of: root.osdCard
        rested: of.shown && of.opacity === 1 && of.scale === 1
        card: Qt.rect(of.x, of.y, of.width, of.height)
        corner: of.radius
    }
}
