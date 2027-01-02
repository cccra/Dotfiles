import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services

// The bar. It has a strip of chips at its start, one in the middle and one at its end,
// and each chip is a file in this folder. A click on a chip opens its panel, which grows
// out of it. windows/BarWindow.qml shows the bar.
Item {
    id: root

    required property ShellScreen screen
    property string openPanel: ""        // the panel open on this monitor, or ""
    property bool broughtOut: false      // it only comes out when asked, and lies over the windows
    property bool inSight: true          // while it is not, all of it goes where it belongs at once
    property real pointer: -1            // where the pointer is along the bar, -1 while it is elsewhere
    property var grown: []               // the chips that a card grows out of now, which draws their background

    readonly property alias bell: bell
    readonly property BarSlider slider: levels.slider            // the slider that is out, or null

    // What is not in use dims while there are windows. Over an empty workspace all is lit, and
    // so is a bar that was brought out, as somebody is looking at it.
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property bool windows: _windows > 0
    readonly property bool strip: _windows > 1          // some can be out of sight, along the strip
    readonly property int _windows: monitor?.activeWorkspace?.toplevels.values.length ?? 0
    readonly property bool dims: windows && !broughtOut

    // ── Room ──
    // Down the left the bar is short on most screens. While it is tight there, the chips
    // leave out some of what they show and move closer together.
    readonly property bool tight: BarMode.vertical && _tight
    property bool _tight: true
    // What everything takes now, with room for whichever chip gets longest under the
    // pointer. What the pointer has brought out does not count by itself, so the layout
    // stays the same while the bar is in use.
    readonly property real _needed: startStrip.y + startStrip.height
        + workspaces.fullLength + 2 * middleStrip.apart
        + endStrip.height - stats.out - toggles.out - levels.out
        + Math.max(stats.most, toggles.most, levels.most)
        + Gaps.end + Theme.borderWidth
    // More than the chips grow by when they are no longer tight. Without it they could
    // go back and forth between the two.
    readonly property int _margin: 300
    on_NeededChanged: Qt.callLater(_judgeRoom)
    onHeightChanged: Qt.callLater(_judgeRoom)
    function _judgeRoom() {
        if (BarMode.vertical) _tight = _needed + (_tight ? _margin : 0) > height;
    }

    // Laid out along the edge in use: its window has turned too, and nothing is on its way.
    readonly property bool settled: (BarMode.vertical ? height > width : width > height)
        && !middleStrip.moving && !workspaces.folding

    // ── Panels ──
    // The chips that each panel can grow from, the usual one first.
    readonly property var panelChips: ({
        calendar: [clock, event],
        tasks: [tasks],
        media: [media, clock],
        system: [stats],
        quick: [levels, toggles],
        displays: [levels, toggles],
        tweaks: [levels, toggles],
        wallpapers: [levels, toggles],
        notifications: [bell]
    })
    property Item clicked: null          // the chip that the open panel was opened from
    onOpenPanelChanged: if (!openPanel) clicked = null

    // With a panel open from one chip, a click on the other one that has it moves it there.
    function togglePanel(name: string, chip: Item) {
        const moves = openPanel === name && chipFor(name, clicked) !== chip;
        clicked = chip;
        if (!moves) Panels.toggleOn(name, screen);
    }
    // The chip that a panel grows from: the one clicked, or else the usual one.
    function chipFor(name: string, clicked: Item): Item {
        const chips = panelChips[name] || [];
        if (clicked && clicked.visible && chips.includes(clicked)) return clicked;
        return chips.find(chip => chip.visible) || null;
    }

    // ── Start ──
    BarStrip {
        id: startStrip
        x: BarMode.vertical ? Theme.barGap : Gaps.start + Theme.borderWidth
        y: BarMode.vertical ? Gaps.start + Theme.borderWidth : Theme.barGap
        spacing: 4

        ClockChip { id: clock; bar: root }
        EventChip { id: event; bar: root }
        TasksChip { id: tasks; bar: root }
        MediaChip {
            id: media
            bar: root
            room: workspaces.start - middleStrip.apart - start
        }
    }

    // ── Middle ──
    // Centred, and moved along when the start or the end needs the room.
    BarStrip {
        id: middleStrip
        x: BarMode.vertical ? Theme.barGap : along
        y: BarMode.vertical ? along : Theme.barGap

        readonly property int apart: 12          // a gap wider than the one between chips
        readonly property real centre: Math.round((BarMode.vertical ? root.height - height : root.width - width) / 2)

        // As far as it can go each way. Across the top the media title is cut to fit, so
        // only the least it can take counts.
        readonly property real first: apart + (BarMode.vertical ? startStrip.y + startStrip.height
            : startStrip.x + (media.visible ? media.x + media.shortest : startStrip.width))
        readonly property real end: (BarMode.vertical ? endStrip.y : endStrip.x) - apart
        readonly property real last: end - (BarMode.vertical ? height : width)

        // How far it has to move from the centre. It makes way as fast as the others grow,
        // and glides back behind them. They are themselves moving, and a Behavior would
        // start over at each step of it, so this works out every frame by itself.
        readonly property real shift: centre - Utils.clamp(centre, first, last)
        property real easedShift: 0
        readonly property bool moving: Math.abs(shift - easedShift) > 0.1
        onShiftChanged: if (!root.inSight) easedShift = shift
        FrameAnimation {
            running: middleStrip.moving
            onTriggered: middleStrip.easedShift += (middleStrip.shift - middleStrip.easedShift)
                                                   * (1 - Math.exp(-frameTime * 1000 / Math.max(1, Theme.time(80))))
        }
        readonly property real along: Math.round(Utils.clamp(centre - easedShift, first, last))

        Workspaces {
            id: workspaces
            bar: root
            room: middleStrip.end - middleStrip.first
            roomPending: stats.pending + toggles.pending + levels.pending
        }
    }

    // ── End ──
    BarStrip {
        id: endStrip
        x: BarMode.vertical ? Theme.barGap : root.width - width - Gaps.end - Theme.borderWidth
        y: BarMode.vertical ? root.height - height - Gaps.end - Theme.borderWidth : Theme.barGap
        spacing: 4

        StatsChip { id: stats; bar: root }
        TogglesChip { id: toggles; bar: root }
        LevelsChip { id: levels; bar: root }
        BellChip { id: bell; bar: root }
        PowerChip { bar: root }
    }
}
