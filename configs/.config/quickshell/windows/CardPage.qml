import QtQuick
import qs.services

// The place of a panel in a PanelCard. When the card has two, the one that is not in it
// has slid out to its side.
Loader {
    id: root

    required property PanelCard card
    property int side: 0                 // where it goes when the other one is in: -1 left, 1 right
    property bool current: true          // it is the one in the card

    property real gone: current ? 0 : 1
    Behavior on gone { enabled: root.card.progress > 0; Drawer.Glide {} }

    x: Theme.pad + side * gone * 40
    y: Theme.pad
    opacity: Math.max(0, 1 - gone * 1.4)     // they overlap for a moment
    visible: opacity > 0
    enabled: current
    active: false
    onLoaded: {
        item.screen = Qt.binding(() => root.card.window.screen);
        item.shown = Qt.binding(() => root.card.open && root.current);
    }
    // As wide as the card, when that is wider than the panel. It keeps its width while it
    // makes way for the other one.
    Binding {
        when: root.current && root.item !== null
        restoreMode: Binding.RestoreNone
        target: root.item
        property: "width"
        value: {
            const cardWidth = root.card.vertical ? 0 : root.card.bodyEnd - root.card.bodyStart;
            return Math.max(root.item?.panelWidth ?? 0, cardWidth) - 2 * Theme.pad;
        }
    }
}
