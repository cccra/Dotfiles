pragma Singleton
import QtQuick
import Quickshell

// The bar item whose tooltip is showing: one the pointer has rested on.
Singleton {
    id: root

    property Item item: null
    property Item _pending: null

    function enter(it: Item) {
        _pending = it;
        if (item) item = it;             // moving along the bar needs no second wait
        else rest.restart();
    }
    function leave(it: Item) {
        if (_pending !== it) return;
        _pending = null;
        rest.stop();
        grace.restart();
    }
    Timer {
        id: rest
        interval: 600
        onTriggered: root.item = root._pending
    }
    Timer {
        id: grace
        interval: 80
        onTriggered: if (!root._pending) root.item = null
    }
}
