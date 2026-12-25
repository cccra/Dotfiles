import QtQuick
import Quickshell
import qs.services

// A panel in the card that grows out of its chip, or out of the bottom of the screen:
//     PanelCard { window: root; name: "media"; page: MediaPanel {} }
// The panel is created when it is first opened, and then kept.
//
// It can have more panels, which the first leads to. The card then stays, and glides to
// the size of the other one while that slides in:
//     PanelCard { …; name: "quick"; page: QuickPanel {}; next: ({ displays: displaysPage }) }
//     Component { id: displaysPage; DisplaysPanel {} }
Drawer {
    id: root

    required property Scope window       // the BarWindow it is in
    required property string name        // as in Panels
    required property Component page     // a panel from panels/
    property var next: ({})              // the panels that this one leads to, by name

    function has(panel: string): bool {
        return panel !== "" && (panel === name || panel in next);
    }

    // ── Which of them is in it ──
    // While it closes, that is still the one that was open.
    property string _current: name
    readonly property string _asked: has(window.openPanel) ? window.openPanel : ""
    on_AskedChanged: {
        if (!_asked) return;
        _pageOf(_asked).active = true;
        _current = _asked;
    }
    readonly property Loader _loader: _pageOf(_current)
    function _pageOf(panel: string): Loader {
        return panel === name ? first : others.itemAt(Object.keys(next).indexOf(panel));
    }
    readonly property Item panel: _loader.item
    readonly property bool typed: panel !== null && panel.typed      // there is text in it

    // ── The chip it grows from ──
    // The one clicked to open it, which it also closes into.
    readonly property Item chip: window.bar.chipFor(name, _clicked)
    property Item _clicked: null
    onOpenChanged: {
        if (open) _clicked = window.bar.clicked;
    }
    Connections {
        target: root.window.bar
        // A click on the other chip that has it moves it there.
        function onClickedChanged() {
            const clicked = root.window.bar.clicked;
            if (root.open && clicked && root.window.bar.chipFor(root.name, clicked) === clicked) root._clicked = clicked;
        }
    }

    // ── Its place ──
    readonly property real _width: panel ? panel.panelWidth : 320
    readonly property real _height: _loader.height + 2 * Theme.pad
    readonly property var _place: {
        if (fromBottom) {
            const start = Math.round((width - _width) / 2);
            return { start: start, end: start + _width };
        }
        if (!chip) return { start: 0, end: 0 };
        // Across the top it can be a little wider than the panel needs.
        return vertical ? window.placement.ofCard(chip, _height, 0) : window.placement.ofCard(chip, _width, 150);
    }

    anchors.fill: parent
    z: open ? 1 : 0
    open: _asked !== ""
    vertical: BarMode.vertical && !fromBottom
    growTime: fromBottom ? 340 : 450
    from: chip ? window.placement.ofChip(chip) : null
    join: window.placement.join
    bodyStart: _place.start
    bodyEnd: _place.end
    depth: vertical ? _width : _height

    // Clicks beside what is in the panel stay on the card.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    CardPage {
        id: first
        card: root
        side: -1
        current: root._current === root.name
        sourceComponent: root.page
    }
    Repeater {
        id: others
        model: Object.keys(root.next)
        CardPage {
            required property string modelData
            card: root
            side: 1
            current: root._current === modelData
            sourceComponent: root.next[modelData]
        }
    }
}
