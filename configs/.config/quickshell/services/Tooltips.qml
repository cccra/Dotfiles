pragma Singleton
import QtQuick
import Quickshell

// The bar item whose tooltip is showing: one the pointer has rested on.
// windows/Tooltip.qml draws it.
Singleton {
    id: root

    property Item item: null
    property Item _hovered: null

    // The pointer arrives on an item.
    function enter(item: Item) {
        _hovered = item;
        if (root.item) root.item = item;     // moving along the bar needs no second wait
        else showing.restart();
    }
    function leave(item: Item) {
        if (_hovered !== item) return;
        _hovered = null;
        showing.stop();
        hiding.restart();
    }
    Timer {
        id: showing
        interval: 600
        onTriggered: root.item = root._hovered
    }
    Timer {
        id: hiding
        interval: 80
        onTriggered: if (!root._hovered) root.item = null
    }
}
