import QtQuick
import Quickshell
import qs.services
import qs.widgets

// New notifications, in a card that grows from the bell, or from the far edge of a panel
// that is in the way, or from the screen edge while the bar is hidden.
Drawer {
    id: root

    required property Scope window       // the BarWindow it is in

    readonly property int most: 4        // shown at once
    readonly property int cardWidth: 340
    readonly property int padding: 8

    readonly property PanelCard _panel: window.front
    readonly property bool belowPanel: window.barShown && _panel !== null && !_panel.fromBottom
        && _panel.bodyEnd > bodyStart

    // The height of the list, which it keeps while it closes and the list is already empty.
    property real _listHeight: 0
    readonly property real _cardHeight: _listHeight + 2 * padding

    readonly property var _place: {
        const placement = window.placement;
        if (BarMode.vertical) return placement.ofCard(window.bar.bell, _cardHeight, 0);
        return { start: placement.last - cardWidth, end: placement.last };
    }

    anchors.fill: parent
    vertical: BarMode.vertical
    open: Notifs.toasting && Notifs.screen === window.screen && window.openPanel !== "notifications"
    bodyStart: _place.start
    bodyEnd: _place.end
    depth: BarMode.vertical ? cardWidth : _cardHeight
    join: belowPanel ? 8 : window.placement.join
    from: {
        if (!window.barShown) return null;
        if (!belowPanel) return window.placement.ofChip(window.bar.bell);
        const inset = Math.min(40, (bodyEnd - bodyStart) / 4);
        const edge = _panel.bodyFar + 3;
        return { key: "panel", start: bodyStart + inset, end: bodyEnd - inset, near: edge, far: edge };
    }

    Column {
        id: list
        x: root.padding
        y: root.padding
        width: root.cardWidth - 2 * root.padding
        spacing: 6
        onImplicitHeightChanged: if (Notifs.toasting) root._listHeight = implicitHeight

        Repeater {
            model: ScriptModel { values: Notifs.toasts.slice(0, root.most) }
            NotificationCard {
                required property var modelData
                width: list.width
                entry: modelData
                toast: true
                onHoveredChanged: entry.hovered = hovered
                onClicked: Notifs.open(entry)
                onClosed: {
                    entry.seen = true;
                    Notifs.hide(entry);
                }
                NumberAnimation on opacity { from: 0; to: 1; duration: Theme.time(250) }
            }
        }
        Txt {
            visible: Notifs.toasts.length > root.most
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "+" + (Notifs.toasts.length - root.most) + " more"
            font.pixelSize: Theme.fontSmall
            color: Theme.dim
        }
    }
}
