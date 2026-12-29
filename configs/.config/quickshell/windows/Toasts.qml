import QtQuick
import Quickshell
import qs.services
import qs.widgets

// New notifications, in a card that grows from the bell, or from the screen edge while the
// bar is hidden. While a panel has that place, the card is on its own, beside the panel.
Drawer {
    id: root

    required property Scope window       // the BarWindow it is in

    readonly property int most: 4        // shown at once
    // Lines of text in each: they share what fits on the laptop's screen. The history has the rest.
    readonly property int lines: Math.min(12, Math.floor(24 / Utils.clamp(Notifs.toasts.length, 1, most)))
    readonly property int cardWidth: 340
    readonly property int padding: 8

    // The height of the list and its foot, which it keeps while it closes and the list is already empty.
    readonly property real _listed: list.contentHeight + (foot.needed ? list.spacing + foot.height : 0)
    on_ListedChanged: if (Notifs.toasting) _listHeight = _listed
    property real _listHeight: 0
    readonly property real _cardHeight: _listHeight + 2 * padding

    // ── What the pointer keeps on the screen ──
    // The notification under it, or all of them while it is on the button for all, so that
    // the button stays in its place.
    readonly property var _held: {
        if (!hovered) return [];
        if (overAll.hovered) return Notifs.toasts;
        return _pointed ? [_pointed] : [];
    }
    on_HeldChanged: Notifs.held = _held
    Component.onDestruction: Notifs.held = []        // its monitor went
    // One that others push off the end does not say that the pointer has left it, but the
    // pointer is on another by then.
    property var _pointed: null
    function _point(entry: var, hovered: bool) {
        if (hovered) _pointed = entry;
        else if (_pointed === entry) _pointed = null;
    }

    // ── Its place ──
    // At the bell, or before the panel that is there. Down the left, or without room before
    // it, that is on the far side of the panel instead.
    readonly property Placement _placement: window.placement
    readonly property PanelCard _panel: window.front
    readonly property var _home: {
        if (BarMode.vertical) return _placement.ofCard(window.bar.bell, _cardHeight, 0);
        return { start: _placement.last - cardWidth, end: _placement.last };
    }
    readonly property var _asked: {
        if (window.openPanel === "notifications") return null;       // it takes over from here
        const { start, end } = _home;
        const apart = _placement.apart;
        const taken = window.barShown && _panel !== null && !_panel.fromBottom
            && _panel.bodyEnd + apart > start && _panel.bodyStart - apart < end;
        if (!taken) return { start, end, tied: true, lift: 0 };
        const before = _panel.bodyStart - apart;
        if (!BarMode.vertical && before - cardWidth >= _placement.first)
            return { start: before - cardWidth, end: before, tied: false, lift: 0 };
        return { start, end, tied: false, lift: _panel.depth + apart };
    }
    property var _place: ({ start: 0, end: 0, tied: true, lift: 0 })
    on_AskedChanged: if (_asked) _place = _asked
    Component.onCompleted: if (_asked) _place = _asked

    readonly property alias hovered: over.hovered
    HoverHandler { id: over }            // on the card

    anchors.fill: parent
    vertical: BarMode.vertical
    open: Notifs.toasting && Notifs.screen === window.screen && window.openPanel !== "notifications"
    bodyStart: _place.start
    bodyEnd: _place.end
    depth: BarMode.vertical ? cardWidth : _cardHeight
    join: _placement.join
    from: window.barShown ? _placement.ofChip(window.bar.bell) : null
    tied: _place.tied
    lift: _place.lift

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
            onHoveredChanged: root._point(entry, hovered)
            onClicked: Notifs.open(entry)
            onClosed: Notifs.dismiss(entry)
        }
    }

    // ── The foot: how many more there are, and a button for all of them at once ──
    Item {
        id: foot
        readonly property bool needed: Notifs.toasts.length > 1      // one has its cross
        readonly property int more: Notifs.toasts.length - root.most
        visible: opacity > 0
        enabled: needed
        opacity: needed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.time(180) } }
        x: list.x
        y: list.y + list.contentHeight + list.spacing
        Behavior on y { enabled: foot.visible; Drawer.Glide {} }
        width: list.width
        height: dismissAll.height

        Txt {
            visible: foot.more > 0
            x: Theme.cardPad
            anchors.verticalCenter: parent.verticalCenter
            text: "+" + foot.more + " more"
            font.pixelSize: Theme.fontSmall
            color: Theme.dim
        }
        TextBtn {
            id: dismissAll
            anchors.right: parent.right
            small: true
            label: "Dismiss all"
            onClicked: Notifs.dismissAll()
            HoverHandler { id: overAll }
        }
    }
}
