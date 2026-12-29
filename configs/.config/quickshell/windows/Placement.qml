import QtQuick
import Quickshell
import qs.services

// Where the cards of one monitor go. `start` and `end` are places along the bar, and
// `near` and `far` are distances from its screen edge, for a bar at the top as well as
// one at the left.
QtObject {
    id: root

    required property ShellScreen screen
    property real barOffset: 0           // how far the bar has moved out of sight, below 0

    // The screen is null for a moment when a monitor goes.
    readonly property real length: (BarMode.vertical ? screen?.height : screen?.width) ?? 0
    // The outermost places: level with the edges of the windows, inside their border.
    readonly property real first: Gaps.start + Theme.borderWidth
    readonly property real last: length - Gaps.end - Theme.borderWidth
    // From a chip to its card. The border around a card is level with the edges of the
    // windows, and the card starts inside it.
    readonly property int join: Theme.barZone + Gaps.near + Theme.borderWidth - Theme.barGap - Theme.barSize
    // From one card to another beside it: their borders are as far apart as those of windows.
    readonly property int apart: 2 * (Tweaks.now.gaps_in + Theme.borderWidth)

    // The place of a chip, for a Drawer to grow out of.
    function ofChip(chip: Item): var {
        return {
            key: chip.toString(),
            start: chip.start,
            end: chip.end,
            near: Theme.barGap + barOffset,
            far: Theme.barGap + Theme.barSize + barOffset
        };
    }

    // The place of a card of this size that grows out of a chip. It goes against the edge
    // of the windows on its side of the screen, if it can still cover its chip from
    // there, stretching by up to `stretch` to do so. Otherwise it is centred on the chip.
    function ofCard(chip: Item, size: real, stretch: real): var {
        // A chip that is still sliding open counts at its full length, so that the card
        // opens in its final place.
        const chipStart = chip.start - chip.pending;
        const chipEnd = chip.end;
        size = Math.max(size, chipEnd - chipStart);

        if (chipStart + chipEnd < length) {
            const reach = Math.max(size, chipEnd - first);
            if (reach <= size + stretch) return { start: first, end: first + reach };
        } else {
            const reach = Math.max(size, last - chipStart);
            if (reach <= size + stretch) return { start: last - reach, end: last };
        }
        const start = Math.round(Utils.clamp((chipStart + chipEnd - size) / 2, first, last - size));
        return { start: start, end: start + size };
    }
}
