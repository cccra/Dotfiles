import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.widgets
import qs.bar

// Quickshell's bar on one monitor, and everything that grows out of it: the open
// panel, notification toasts and tooltips. The launcher grows from the bottom of the
// screen, and the volume and brightness readout floats on its own.
//
// There are two windows, and neither ever changes size, which would flicker. The
// stage covers the monitor and holds what grows; the strip holds the bar, and is
// mapped second so that it sits on top. Hyprland blurs a window's whole area
// again whenever anything beneath it moves, so the stage asks for blur only while
// something is on it.
Scope {
    id: win

    required property ShellScreen screen

    readonly property bool vertical: BarMode.vertical
    readonly property string wanted: Panels.screen === screen && !Panels.overlay ? Panels.active : ""
    readonly property bool panelOpen: wanted !== ""
    onWantedChanged: {
        if (wanted) keys.forceActiveFocus();
        else bar.opener = null;
        // `pointed` is about the last panel until the bindings catch up.
        visited = false;
        Qt.callLater(() => visited = pointed);
        leaving.stop();
        if (wanted !== "launcher") summoned = false;
    }

    // ── Over a fullscreen window the bar steps aside, and comes back for a panel ──
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property bool fullscreen: monitor !== null && monitor.activeWorkspace !== null
        && monitor.activeWorkspace.toplevels.values.some(t => t.wayland && t.wayland.fullscreen)
    readonly property bool barShown: (panelOpen && wanted !== "launcher") || (!fullscreen && (!BarMode.hidden || peeking))

    // ── While hidden, it comes out along whichever edge the pointer rests on, top or left ──
    // The edges are as deep as the gap and border beside a window, so windows lose
    // nothing to them. Over a fullscreen window they are the window's own.
    readonly property bool reachable: BarMode.hidden && !fullscreen
    readonly property bool atTop: topEdge.hovered
    readonly property bool atLeft: leftEdge.hovered
    // In the corner, the layout in use wins.
    readonly property string reaching: atTop && atLeft ? (BarMode.vertical ? "left" : "top") : atTop ? "top" : atLeft ? "left" : ""
    readonly property bool onBar: overBar.hovered || grip.containsMouse || grip.pressed
    property bool peeking: false
    property bool turning: false
    onReachingChanged: rest.restart()
    onOnBarChanged: rest.restart()
    Timer {
        id: rest
        interval: win.turning ? 60 : win.reaching || win.onBar ? 120 : 400
        onTriggered: {
            if (win.reaching && !win.onBar && !win.panelOpen && win.reachable) {
                // It turns while it is out of sight: in first, then round, then out.
                const turn = (win.reaching === "left") !== win.vertical;
                win.turning = turn && win.out === 0;
                if (turn && win.out > 0) {
                    win.peeking = false;
                    return;
                }
                BarMode.reachedOn = win.screen;
                BarMode.reached = win.reaching;
                if (win.turning) restart();
                else win.peeking = true;
            } else {
                win.turning = false;
                win.peeking = win.reachable && (win.onBar || win.reaching !== "");
            }
        }
    }
    // Back in, it returns to the layout that was chosen.
    onOutChanged: {
        if (out > 0 || BarMode.reachedOn !== screen) return;
        BarMode.reached = "";
        if (reaching) rest.restart();
    }
    property real out: barShown ? 1 : 0  // how far it has come out from the screen edge
    readonly property real slide: -(Theme.barZone + 2) * (1 - out)
    Behavior on out { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    // ── The launcher opens when the pointer rests on the bottom edge, where it comes from ──
    // It opens as the pointer arrives, so closing it there leaves it closed.
    property bool summoned: false        // the open launcher was opened this way
    readonly property bool atBottom: bottomEdge.hovered
    onAtBottomChanged: atBottom ? summoning.restart() : summoning.stop()
    Timer {
        id: summoning
        interval: 400
        onTriggered: {
            if (Panels.active || win.fullscreen) return;
            Panels.toggleOn("launcher", win.screen);
            win.summoned = win.wanted === "launcher";
        }
    }

    readonly property bool busy: tipped !== null || panelOpen || toasts.open || osd.visible
        || cards.some(c => c.progress > 0) || toasts.progress > 0
    readonly property Item tipped: Tooltips.item && Tooltips.item.tip && Tooltips.item.QsWindow.window === strip && !panelOpen ? Tooltips.item : null

    // One card per panel, so that one can close while another opens.
    readonly property var cards: [...panels.children].filter(c => c instanceof Drawer)
    readonly property Drawer front: cards.find(c => c.name === wanted) || null

    // ── A panel closes once the pointer has been on it, or on its chip, and left ──
    // One opened from the keyboard waits for the pointer to visit first. The launcher
    // stays wherever the pointer goes, unless the pointer opened it. Any panel stays
    // while something is typed in it, and while the pointer is on the bar: closing
    // under a click there, on the way to another panel, would lose the click.
    readonly property bool leavable: (wanted !== "launcher" || summoned) && front !== null && !front.typed
    // While a panel is open the stage hears about the pointer everywhere on this
    // monitor, so check where it is. A drag that leaves the card still counts.
    readonly property bool onCard: {
        if (!front) return false;
        const at = overCard.point.position, b = front.body;
        // The bottom edge lies over the foot of the launcher, and takes the hover there.
        if (front.fromBottom && atBottom) return true;
        if (!overCard.hovered) return false;
        return overCard.point.pressedButtons !== Qt.NoButton
            || (at.x >= b.x && at.x < b.x + b.width && at.y >= b.y && at.y < b.y + b.height);
    }
    // The stage can have the pointer over a chip too, after a click on a slider.
    readonly property bool onChip: {
        const chip = front ? front.chip : null;
        if (!chip) return false;
        if (chip.hovered) return true;
        const at = overCard.point.position, u = vertical ? at.y : at.x, v = vertical ? at.x : at.y;
        return overCard.hovered && v < Theme.barZone && u >= chip.start && u < chip.end;
    }
    readonly property bool pointed: onCard || onChip
    property bool visited: false
    onPointedChanged: {
        if (pointed) visited = true;
        // A card that shrinks away from under the pointer stays open.
        else if (front && front.resizing) visited = false;
    }
    readonly property bool away: !pointed && !onBar
    onAwayChanged: away && panelOpen ? leaving.restart() : leaving.stop()
    Timer {
        id: leaving
        interval: 400
        onTriggered: if (win.visited && win.panelOpen && win.leavable) Panels.close()
    }

    // ── Placement ──
    // The border around a card is level with the edges of the windows, and the card
    // starts inside it.
    readonly property int join: Theme.barZone + Gaps.near + Theme.borderWidth - Theme.barGap - Theme.barSize
    readonly property real length: vertical ? screen.height : screen.width
    function chipBounds(chip) {
        return { key: chip.toString(), start: chip.start, end: chip.end,
                 near: Theme.barGap + slide, far: Theme.barGap + Theme.barSize + slide };
    }
    // Where a card of the given size goes: against the edge of the windows on its
    // side of the screen if it can still cover its chip from there, stretching up
    // to `stretch` to do so, and otherwise centred on the chip. A chip that is still
    // sliding open counts at its full length, so the card opens in its final place.
    function placed(chip, size, stretch) {
        const lo = Gaps.start + Theme.borderWidth, hi = length - Gaps.end - Theme.borderWidth, from = chip.start - chip.pending, chipSize = chip.end - from;
        size = Math.max(size, chipSize);
        if (from + chip.end < length) {
            const reach = Math.max(size, chip.end - lo);
            if (reach <= size + stretch) return { start: lo, end: lo + reach };
        } else {
            const reach = Math.max(size, hi - from);
            if (reach <= size + stretch) return { start: hi - reach, end: hi };
        }
        const start = Math.round(Math.max(lo, Math.min(hi - size, (from + chip.end - size) / 2)));
        return { start: start, end: start + size };
    }

    PanelWindow {
        id: stage
        screen: win.screen
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-stage"
        WlrLayershell.keyboardFocus: win.panelOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        readonly property Region everything: Region { width: stage.width; height: stage.height }
        BackgroundEffect.blurRegion: win.busy ? everything : null

        // Clicks reach the panel and the toasts; everywhere else they pass through.
        mask: Region {
            Region { item: win.front ? win.front.body : null }
            Region { item: toasts.body }
            Region { item: grip.visible ? grip : null }
            Region { width: topEdge.width; height: topEdge.height }
            Region { width: leftEdge.width; height: leftEdge.height }
            Region { x: bottomEdge.x; y: bottomEdge.y; width: bottomEdge.width; height: bottomEdge.height }
            Region { width: grip.pressed ? stage.width : 0; height: stage.height }
        }

        component Edge: Item {
            readonly property alias hovered: over.hovered
            visible: win.reachable
            z: 2
            HoverHandler { id: over }
        }
        Edge {
            id: topEdge
            width: win.reachable ? stage.width : 0
            height: win.reachable ? Gaps.top + Theme.borderWidth : 0
        }
        Edge {
            id: leftEdge
            width: win.reachable ? Gaps.left + Theme.borderWidth : 0
            height: win.reachable ? stage.height : 0
        }
        Edge {
            id: bottomEdge
            visible: !win.fullscreen
            x: Math.round((stage.width - width) / 2)
            y: stage.height - height
            width: win.fullscreen ? 0 : Theme.launcherWidth
            height: win.fullscreen ? 0 : Gaps.bottom + Theme.borderWidth
        }

        // The pointer on a slider that is out on the bar. A drag ends when the pointer
        // leaves its window, so this one takes it: it reaches across the monitor.
        MouseArea {
            id: grip
            z: 2                         // above the panels, which would take the hover
            property BarSlider slider: null
            readonly property BarSlider out: bar.slider
            onOutChanged: if (!pressed) take()
            function take() {
                if (slider) slider.over = slider.held = false;
                slider = out;
                if (slider) slider.over = containsMouse;
            }
            readonly property real from: slider ? slider.trackStart : 0
            visible: slider !== null
            x: win.vertical ? 0 : from
            y: win.vertical ? from : 0
            width: win.vertical ? Theme.barZone : slider ? slider.trackLength : 0
            height: win.vertical ? (slider ? slider.trackLength : 0) : Theme.barZone
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            // A press on the icon's own place is a click unless it moves.
            property real tapped: -1
            function along(e) { return win.vertical ? e.y : e.x; }
            function follow(e) {
                if (tapped >= 0 && Math.abs(along(e) - tapped) < 4) return;
                tapped = -1;
                slider.moveTo(from + along(e));
            }
            onContainsMouseChanged: if (slider) slider.over = containsMouse
            onPressedChanged: {
                if (slider) slider.held = pressed && pressedButtons === Qt.LeftButton;
                if (!pressed && slider !== out) take();
            }
            onPressed: e => {
                if (e.button !== Qt.LeftButton) return;
                tapped = along(e) >= slider.iconStart ? along(e) : -1;
                follow(e);
            }
            onPositionChanged: e => { if (e.buttons & Qt.LeftButton) follow(e); }
            onClicked: e => {
                if (e.button === Qt.RightButton) slider.rightClicked();
                else if (e.button === Qt.MiddleButton) slider.middleClicked();
                else if (tapped >= 0) slider.clicked();
            }
            property int turned: 0
            onWheel: e => {
                turned += e.angleDelta.y;
                while (Math.abs(turned) >= 120) {
                    const step = Math.sign(turned);
                    turned -= step * 120;
                    slider.scrolled(step);
                }
            }
        }

        HyprlandFocusGrab {
            // The keyboard follows the pointer between these windows. The launcher is
            // typed into, so it has the grab to itself: a click on the bar closes it.
            windows: win.wanted === "launcher" ? [stage] : [stage, strip]
            active: win.panelOpen
            onCleared: Panels.dismiss(win.wanted)
        }
        Item {
            id: keys
            focus: true
            Keys.forwardTo: win.front && win.front.panel ? [win.front.panel] : []
            Keys.onEscapePressed: Panels.close()
        }

        // ── Panels ──
        Item {
            id: panels
            anchors.fill: parent
            HoverHandler { id: overCard }
            Repeater {
                model: ["calendar", "tasks", "media", "system", "quick", "notifications", "launcher"]
                Drawer {
                    id: card
                    required property string modelData
                    readonly property string name: modelData
                    // The chip clicked to open it, which it also closes into.
                    property Item opener: null
                    onOpenChanged: if (open) opener = bar.opener
                    Connections {
                        target: bar
                        function onOpenerChanged() {
                            if (card.open && bar.opener && bar.chipFor(card.name, bar.opener) === bar.opener) card.opener = bar.opener;
                        }
                    }
                    readonly property Item chip: bar.chipFor(name, opener)
                    readonly property Item panel: page.item
                    readonly property bool typed: page.item !== null && page.item.typed === true
                    readonly property real cardWidth: page.panelWidth
                    readonly property real cardHeight: page.height + 2 * Theme.pad
                    readonly property var spot: {
                        if (fromBottom) {
                            const start = Math.round((width - cardWidth) / 2);
                            return { start: start, end: start + cardWidth };
                        }
                        return chip ? win.placed(chip, vertical ? cardHeight : cardWidth, vertical ? 0 : 150) : { start: 0, end: 0 };
                    }

                    anchors.fill: parent
                    z: open ? 1 : 0
                    fromBottom: name === "launcher"
                    vertical: win.vertical && !fromBottom
                    open: win.wanted === name
                    from: chip ? win.chipBounds(chip) : null
                    join: win.join
                    bodyStart: spot.start
                    bodyEnd: spot.end
                    depth: vertical ? cardWidth : cardHeight

                    // Clicks on the card's padding stay on the card.
                    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
                    PanelLoader {
                        id: page
                        x: Theme.pad
                        y: Theme.pad
                        name: card.name
                        shown: card.open
                        stretched: card.vertical ? 0 : card.bodyEnd - card.bodyStart
                        screen: win.screen
                    }
                }
            }
        }

        // ── Toasts ──
        // They grow from the bell, or from the far edge of a panel that is in the way,
        // or from the screen edge while the bar is hidden.
        Drawer {
            id: toasts
            readonly property int cardWidth: 340
            readonly property bool below: win.barShown && win.front !== null && !win.front.fromBottom && win.front.bodyEnd > bodyStart
            readonly property real inset: Math.min(40, (bodyEnd - bodyStart) / 4)
            readonly property real listSize: listHeight + 16
            readonly property var spot: win.vertical ? win.placed(bar.bell, listSize, 0)
                : { start: win.length - Gaps.end - Theme.borderWidth - cardWidth, end: win.length - Gaps.end - Theme.borderWidth }
            readonly property int count: 4   // most shown at once

            anchors.fill: parent
            vertical: win.vertical
            open: Notifs.toasting && Notifs.screen === win.screen && win.wanted !== "notifications"
            from: !win.barShown ? null
                : below ? { key: "panel", start: bodyStart + inset, end: bodyEnd - inset, near: win.front.bodyFar + 3, far: win.front.bodyFar + 3 }
                : win.chipBounds(bar.bell)
            join: below ? 8 : win.join
            bodyStart: spot.start
            bodyEnd: spot.end
            // Keep the size while closing, when the list is already empty.
            property real listHeight: 0
            depth: win.vertical ? cardWidth : listSize

            Column {
                id: list
                x: 8
                y: 8
                width: toasts.cardWidth - 16
                spacing: 6
                onImplicitHeightChanged: if (Notifs.toasting) toasts.listHeight = implicitHeight
                Repeater {
                    model: ScriptModel { values: Notifs.toasts.slice(0, toasts.count) }
                    NotificationCard {
                        id: card
                        required property var modelData
                        toast: true
                        width: list.width
                        entry: modelData
                        onHoveredChanged: entry.hovered = hovered
                        onClicked: Notifs.open(entry)
                        onClosed: { entry.seen = true; Notifs.hide(entry); }
                        NumberAnimation on opacity { from: 0; to: 1; duration: 250 }
                    }
                }
                Txt {
                    visible: Notifs.toasts.length > toasts.count
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "+" + (Notifs.toasts.length - toasts.count) + " more"
                    color: Theme.dim
                    font.pixelSize: 10
                }
            }
        }

        // ── Volume and brightness ──
        OsdCard {
            id: osd
            shown: Levels.shown && Levels.screen === win.screen
            anchors.horizontalCenter: parent.horizontalCenter
            y: (win.vertical || !win.barShown ? 0 : Theme.barZone) + 14
        }

        // ── Tooltip ──
        Rectangle {
            id: tip
            readonly property point at: {
                const t = win.tipped;
                if (!t) return Qt.point(0, 0);
                t.x; t.width; t.height;
                const p = t.mapToItem(null, 0, 0);
                return win.vertical
                    ? Qt.point(Theme.barZone + 5, Math.max(4, Math.min(win.length - height - 4, p.y + (t.height - height) / 2)))
                    : Qt.point(Math.max(4, Math.min(win.length - width - 4, p.x + (t.width - width) / 2)), Theme.barZone + 5);
            }
            visible: win.tipped !== null
            x: Math.round(at.x)
            y: Math.round(at.y)
            width: tipText.width + 16
            height: tipText.height + 10
            radius: 8
            color: Theme.bg
            border.color: Theme.border
            Txt {
                id: tipText
                anchors.centerIn: parent
                width: Math.min(implicitWidth, 300)
                text: win.tipped ? win.tipped.tip : ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                font.pixelSize: 11
            }
        }
    }

    PanelWindow {
        id: strip
        screen: win.screen
        visible: stage.backingWindowVisible
        color: "transparent"
        anchors.top: true
        anchors.left: true
        anchors.right: !win.vertical
        anchors.bottom: win.vertical
        implicitWidth: win.vertical ? Theme.barZone + 1 : win.screen.width
        implicitHeight: win.vertical ? win.screen.height : Theme.barZone + 1
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: !BarMode.hidden || (win.barShown && !win.fullscreen) ? Theme.barZone : 0   // windows make room while it is out
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-bar"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        // All of the bar, but for a slider that is out; nothing while it is dragged.
        mask: Region {
            width: grip.pressed ? 0 : win.vertical ? Math.max(0, Theme.barZone + win.slide) : strip.width
            height: win.vertical ? strip.height : Math.max(0, Theme.barZone + win.slide)
            Region {
                intersection: Intersection.Subtract
                x: grip.x
                y: grip.y
                width: grip.visible ? grip.width : 0
                height: grip.height
            }
        }

        Item {
            anchors.fill: parent
            // A panel opened with the pointer on the bar leaves the keyboard here.
            focus: true
            Keys.forwardTo: [keys]
            HoverHandler { id: overBar }
            Bar {
                id: bar
                screen: win.screen
                width: win.vertical ? Theme.barZone : strip.width
                height: win.vertical ? strip.height : Theme.barZone
                x: win.vertical ? win.slide : 0
                y: win.vertical ? 0 : win.slide
                openPanel: win.wanted
                pointer: !overBar.hovered ? -1 : win.vertical ? overBar.point.position.y : overBar.point.position.x
                grown: [
                    ...win.cards.map(c => c.joined ? c.chip : null),
                    toasts.joined && toasts.from && !toasts.below ? bar.bell : null
                ]
            }
        }
    }
}
