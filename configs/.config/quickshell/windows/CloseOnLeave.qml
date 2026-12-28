import QtQuick
import Quickshell
import qs.services

// Closes a panel once the pointer has been on it, or on its chip, and left. One opened
// from the keyboard waits for the pointer to visit first. While the pointer is on the bar
// or a notification any panel stays: closing under a click there, on the way to another
// panel, would lose the click, and notifications move when a panel beside them closes.
Scope {
    id: root

    property string panel: ""            // the one that is open, or ""
    property bool allowed: true          // it may close
    property bool pointed: false         // the pointer is on it or on its chip
    property bool pointerNear: false     // the pointer is on the bar or a notification
    property bool resizing: false        // it grows or shrinks

    property bool _visited: false
    onPanelChanged: {
        // `pointed` is about the last panel until everything has caught up.
        _visited = false;
        Qt.callLater(() => _visited = pointed);
        leaving.stop();
    }
    onPointedChanged: {
        if (pointed) _visited = true;
        // A card that shrinks away from under the pointer stays open.
        else if (panel && resizing) _visited = false;
    }

    readonly property bool _away: !pointed && !pointerNear
    on_AwayChanged: _away && panel ? leaving.restart() : leaving.stop()
    Timer {
        id: leaving
        interval: 400
        onTriggered: if (root._visited && root.panel && root.allowed) Panels.close()
    }
}
