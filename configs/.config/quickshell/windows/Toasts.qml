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
    // Lines of text in each: they share what fits on the laptop's screen. The history has the rest.
    readonly property int lines: Math.min(12, Math.floor(24 / Utils.clamp(Notifs.toasts.length, 1, most)))
    readonly property int cardWidth: 340
    readonly property int padding: 8

    readonly property PanelCard _panel: window.front
    readonly property bool belowPanel: window.barShown && _panel !== null && !_panel.fromBottom
        && _panel.bodyEnd > bodyStart

    // The height of the list, which it keeps while it closes and the list is already empty.
    readonly property real _listed: list.contentHeight + (rest.visible ? list.spacing + rest.height : 0)
    on_ListedChanged: if (Notifs.toasting) _listHeight = _listed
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

    CardList {
        id: list
        x: root.padding
        y: root.padding
        width: root.cardWidth - 2 * root.padding
        height: root.height              // whatever it needs: the card shows as much as there is
        spacing: 6
        interactive: false
        model: ScriptModel { values: Notifs.toasts.slice(0, root.most) }
        delegate: NotificationCard {
            required property var modelData
            width: list.width
            entry: modelData
            toast: true
            lines: root.lines
            onHoveredChanged: entry.hovered = hovered
            onClicked: Notifs.open(entry)
            onClosed: {
                entry.seen = true;
                Notifs.hide(entry);
            }
        }
    }
    Txt {
        id: rest
        readonly property int count: Notifs.toasts.length - root.most
        visible: count > 0
        x: list.x
        y: list.y + list.contentHeight + list.spacing
        Behavior on y { enabled: rest.visible; Drawer.Glide {} }
        width: list.width
        horizontalAlignment: Text.AlignHCenter
        text: "+" + count + " more"
        font.pixelSize: Theme.fontSmall
        color: Theme.dim
    }
}
