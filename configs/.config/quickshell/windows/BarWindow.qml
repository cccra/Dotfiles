import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.bar
import qs.panels

// The bar on one monitor, and everything that grows out of it: the open panel, new
// notifications and tooltips. The launcher grows from the bottom of the screen, where the hints
// for keybindings show too, and the volume and brightness readout floats on its own.
//
// There are three windows for these, and none ever changes size, which would flicker. The
// stage covers the monitor and holds what grows. The strip holds the bar, and is
// mapped after it so that it sits on top. Tooltips and the readout have a window that
// covers the monitor too: glass has one edge width for each window, and they are too
// thin for that of the panels. Two more lie below these: one for drop shadows, see Shadows.qml,
// and one for the wallpaper between the windows and the bar, see BarFade.qml.
Scope {
    id: root

    required property ShellScreen screen

    readonly property alias bar: bar
    readonly property alias placement: placement
    readonly property bool barShown: hiddenBar.shown

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property bool fullscreen:
        monitor?.activeWorkspace?.toplevels.values.some(window => window.wayland?.fullscreen) ?? false

    // ── The open panel ──
    readonly property string openPanel: Panels.screen === screen && !Panels.overlay ? Panels.active : ""
    // Its card. Panels have their own, so that one can close while another opens, except
    // for one that leads to others: those share a card.
    readonly property var cards: [...panels.children]
    readonly property PanelCard front: cards.find(card => card.has(openPanel)) || null
    onOpenPanelChanged: {
        if (openPanel) keys.forceActiveFocus();
        if (openPanel !== "launcher") summoned = false;
    }

    // ── The launcher opens when the pointer rests on the bottom edge, where it comes from ──
    // It opens as the pointer arrives, so closing it there leaves it closed.
    property bool summoned: false        // the open launcher was opened this way
    readonly property bool atBottom: bottomEdge.hovered
    onAtBottomChanged: atBottom ? summoning.restart() : summoning.stop()
    Timer {
        id: summoning
        interval: 400
        onTriggered: {
            if (Panels.active || root.fullscreen || Review.on) return;
            Panels.toggleOn("launcher", root.screen);
            root.summoned = root.openPanel === "launcher";
        }
    }

    // ── Where the pointer is ──
    readonly property bool pointerOnBar: overBar.hovered || grip.containsMouse || grip.pressed
    // While a panel is open the stage hears about the pointer everywhere on this
    // monitor, so check where it is. A drag that leaves the card still counts.
    readonly property bool pointerOnCard: {
        if (!front) return false;
        // The bottom edge lies over the foot of the launcher, and takes the hover there.
        if (front.fromBottom && atBottom) return true;
        if (!overStage.hovered) return false;
        if (overStage.point.pressedButtons !== Qt.NoButton) return true;
        const at = overStage.point.position;
        const card = front.body;
        return at.x >= card.x && at.x < card.x + card.width && at.y >= card.y && at.y < card.y + card.height;
    }
    readonly property bool pointerOnChip: {
        const chip = front ? front.chip : null;
        if (!chip) return false;
        if (chip.hovered) return true;
        // The stage can have the pointer over a chip too, after a click on a slider.
        const at = overStage.point.position;
        const along = BarMode.vertical ? at.y : at.x;
        const away = BarMode.vertical ? at.x : at.y;
        return overStage.hovered && away < Theme.barZone && along >= chip.start && along < chip.end;
    }

    // ── What each part does is in a file of its own ──
    HiddenBar {
        id: hiddenBar
        screen: root.screen
        fullscreen: root.fullscreen
        panelOnBar: root.openPanel !== "" && root.openPanel !== "launcher"
        atTop: topEdge.hovered
        atLeft: leftEdge.hovered
        pointerOnBar: root.pointerOnBar
        dragging: grip.pressed
        settled: bar.settled && fade.settled
        moves: [overBar.point.position, topEdge.at, leftEdge.at]
    }
    Placement {
        id: placement
        screen: root.screen
        barOffset: hiddenBar.offset
    }
    CloseOnLeave {
        panel: root.openPanel
        pointed: root.pointerOnCard || root.pointerOnChip
        pointerNear: root.pointerOnBar || toasts.hovered
        resizing: root.front !== null && root.front.resizing
        // The launcher stays wherever the pointer goes, unless the pointer opened it. Any
        // panel stays while something is typed in it.
        allowed: root.front !== null && !root.front.typed && (root.openPanel !== "launcher" || root.summoned)
    }

    // ── What of its glass is in sight ──
    readonly property bool _panelsShow: stage.busy
    readonly property bool _glassShows: hiddenBar.shown || hiddenBar.out > 0 || stage.busy || small.visible
    readonly property bool _glassOver: hiddenBar.comesOver || stage.busy || small.visible     // over windows, if it is in sight
    on_PanelsShowChanged: Qt.callLater(_tellSight)
    on_GlassOverChanged: Qt.callLater(_tellSight)
    on_GlassShowsChanged: Qt.callLater(_tellSight)
    Component.onCompleted: _tellSight()
    function _tellSight() { Tweaks.inSight(screen?.name ?? "", _glassShows, _glassOver, _panelsShow); }
    Connections {
        target: Hyprland
        // Its config starts afresh.
        function onRawEvent(event) { if (event.name === "configreloaded") root._tellSight(); }
    }

    // ── The shadows ──
    LazyLoader {
        active: Theme.shadowSize > 0
        Shadows {
            screen: root.screen
            drawers: [...root.cards, toasts]
            hintsCard: hints
            osdCard: osd
        }
    }

    // ── Windows fade or slide out of sight under the bar ──
    BarFade {
        id: fade
        screen: root.screen
        ready: hiddenBar.comesOver
        over: ready && bar.windows
        beneath: !ready && bar.strip
        out: hiddenBar.out
    }

    // ── The stage ──
    PanelWindow {
        id: stage
        screen: root.screen
        visible: fade.backingWindowVisible
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-stage"
        WlrLayershell.keyboardFocus: root.openPanel ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        // Glass and blur are worked out again for the whole window whenever anything beneath it
        // moves, so it has them only while something is on the stage. The glass has its own blur,
        // and Hyprland is asked for one only without it.
        readonly property bool busy: root.openPanel !== "" || root.cards.some(card => card.progress > 0)
            || toasts.open || toasts.progress > 0 || hints.visible
        readonly property Region everything: Region { width: stage.width; height: stage.height }
        BackgroundEffect.blurRegion: busy && !Tweaks.glassy ? everything : null

        // Clicks reach what is listed here; everywhere else they pass through.
        mask: Region {
            Region { item: root.front ? root.front.body : null }
            Region { item: toasts.body }
            Region { item: grip.visible ? grip : null }
            Region { width: topEdge.width; height: topEdge.height }
            Region { width: leftEdge.width; height: leftEdge.height }
            Region { x: bottomEdge.x; y: bottomEdge.y; width: bottomEdge.width; height: bottomEdge.height }
            Region { width: grip.pressed ? stage.width : 0; height: stage.height }
        }

        // ── Keyboard ──
        Item {
            id: keys
            focus: true
            Keys.forwardTo: root.front && root.front.panel ? [root.front.panel] : []
            Keys.onEscapePressed: Panels.close()
        }
        HyprlandFocusGrab {
            // The keyboard follows the pointer between these windows. The launcher is
            // typed into, so it has the grab to itself: a click on the bar closes it.
            windows: root.openPanel === "launcher" ? [stage] : [stage, strip]
            active: root.openPanel !== ""
            onCleared: Panels.dismiss(root.openPanel)
        }

        // ── Panels: to add one, make it in panels/ and list it here and in bar/Bar.qml ──
        Item {
            id: panels
            anchors.fill: parent
            HoverHandler { id: overStage }

            PanelCard { window: root; name: "calendar"; page: CalendarPanel {} }
            PanelCard { window: root; name: "tasks"; page: TasksPanel {} }
            PanelCard { window: root; name: "media"; page: MediaPanel {} }
            PanelCard { window: root; name: "system"; page: SystemPanel {} }
            PanelCard {
                window: root
                name: "quick"
                page: QuickPanel {}
                next: ({ displays: displaysPage, tweaks: tweaksPage })
                Component { id: displaysPage; DisplaysPanel {} }
                Component { id: tweaksPage; TweaksPanel {} }
            }
            PanelCard { window: root; name: "wallpapers"; page: WallpaperPanel {} }
            PanelCard { window: root; name: "notifications"; page: NotificationPanel {} }
            PanelCard { window: root; name: "launcher"; fromBottom: true; page: LauncherPanel {} }
        }

        // ── The rest ──
        Toasts {
            id: toasts
            window: root
        }
        HintsCard {
            id: hints
            z: 3                         // clicks pass through it
            shown: Hints.shown && Hints.screen === root.screen
            room: stage.width - 32
            anchors.horizontalCenter: parent.horizontalCenter
            y: stage.height - height - Gaps.bottom - 14
        }

        // ── Edges that the pointer can reach for ──
        // They are as deep as the gap and border beside a window, so windows lose nothing
        // to them. With gaps and borders off they take the outermost pixels of the windows.
        component Edge: Item {
            readonly property alias hovered: over.hovered
            readonly property point at: over.point.position
            function depth(gap: int): int { return Math.max(2, gap + Theme.borderWidth); }
            z: 2
            HoverHandler { id: over }
        }
        Edge {
            id: topEdge
            visible: hiddenBar.reachable
            width: visible ? stage.width : 0
            height: visible ? depth(Gaps.top) : 0
        }
        Edge {
            id: leftEdge
            visible: hiddenBar.reachable
            width: visible ? depth(Gaps.left) : 0
            height: visible ? stage.height : 0
        }
        Edge {
            id: bottomEdge
            visible: !root.fullscreen
            x: Math.round((stage.width - width) / 2)
            y: stage.height - height
            width: visible ? Theme.launcherWidth : 0
            height: visible ? depth(Gaps.bottom) : 0
        }

        // The pointer on a slider that is out on the bar.
        SliderGrip {
            id: grip
            bar: bar
            z: 2                         // above the panels, which would take the hover
        }
    }

    // ── The strip ──
    PanelWindow {
        id: strip
        screen: root.screen
        visible: stage.backingWindowVisible
        color: "transparent"
        anchors.top: true
        anchors.left: true
        anchors.right: !BarMode.vertical
        anchors.bottom: BarMode.vertical
        // The screen is null for a moment when a monitor goes.
        implicitWidth: BarMode.vertical ? Theme.barZone + 1 : root.screen?.width ?? 0
        implicitHeight: BarMode.vertical ? root.screen?.height ?? 0 : Theme.barZone + 1
        // Windows make room for it, unless it is hidden: then it comes out over them.
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: BarMode.hidden ? 0 : Theme.barZone
        onExclusiveZoneChanged: fitting.restart()
        readonly property bool down: BarMode.vertical
        onDownChanged: fitting.restart()
        Timer {
            id: fitting              // the windows, once Hyprland has made the room
            interval: 100
            onTriggered: Quickshell.execDetached(["hyprctl", "eval", "fit_strip()"])
        }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-bar"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        // Clicks reach all of the bar but a slider that is out, and nothing while that is dragged.
        mask: Region {
            readonly property real depth: Math.max(0, Theme.barZone + hiddenBar.offset)
            width: grip.pressed ? 0 : BarMode.vertical ? depth : strip.width
            height: BarMode.vertical ? strip.height : depth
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
                screen: root.screen
                x: BarMode.vertical ? hiddenBar.offset : 0
                y: BarMode.vertical ? 0 : hiddenBar.offset
                width: BarMode.vertical ? Theme.barZone : strip.width
                height: BarMode.vertical ? strip.height : Theme.barZone
                openPanel: root.openPanel
                broughtOut: hiddenBar.comesOver
                inSight: hiddenBar.out > 0
                pointer: {
                    // Nothing opens under it before the bar is all the way out.
                    if (!overBar.hovered || hiddenBar.shown && hiddenBar.out < 1) return -1;
                    return BarMode.vertical ? overBar.point.position.y : overBar.point.position.x;
                }
                grown: {
                    const chips = root.cards.filter(card => card.joined).map(card => card.chip);
                    if (toasts.joined && toasts.from) chips.push(bar.bell);
                    return chips;
                }
            }
        }
    }

    // ── Tooltips, and the volume and brightness readout ──
    PanelWindow {
        id: small
        screen: root.screen
        // Only while there is something on it: its glass, all over the screen, is worked out again
        // whenever a window below it is drawn. This can't go by their `visible`, which stays false
        // in a window that is not there, so that it would never come back.
        visible: stage.backingWindowVisible && (tooltip.present || osd.present)
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-small"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}                  // clicks pass through

        readonly property Region everything: Region { width: small.width; height: small.height }
        BackgroundEffect.blurRegion: everything

        OsdCard {
            id: osd
            shown: Osd.shown && Osd.screen === root.screen
            anchors.horizontalCenter: parent.horizontalCenter
            // Below notifications that are there, beside a panel.
            readonly property real usual: (BarMode.vertical || !root.barShown ? 0 : Theme.barZone) + 14
            readonly property bool taken: toasts.body.visible && toasts.body.y < usual + height
                && toasts.body.x < x + width && toasts.body.x + toasts.body.width > x
            y: taken ? Math.max(usual, toasts.body.y + toasts.body.height + 14) : usual
        }
        Tooltip {
            id: tooltip
            length: placement.length
            item: {
                const item = Tooltips.item;
                const here = item && item.tip && item.QsWindow.window === strip;
                return here && !root.openPanel ? item : null;
            }
        }
    }
}
