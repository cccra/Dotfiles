import QtQuick
import Quickshell.Services.Mpris
import qs.services

// What is playing. A right click plays or pauses, and the wheel changes track.
BarChip {
    id: root

    property real room: Infinity         // the most it can take along the bar: the title is cut to fit
    readonly property int shortest: 68   // the least it takes, with a few letters of the title
    readonly property int _besides: 28   // what the icon and the space around it take of that

    readonly property MprisPlayer player: Media.current
    readonly property bool playing: player !== null && player.isPlaying

    readonly property string title: {
        if (!player) return "";
        const parts = [_cut(player.trackArtist, 20), _cut(player.trackTitle, 32)];
        return parts.filter(part => part).join(" - ");
    }
    function _cut(text: string, length: int): string {
        return text.length > length ? text.slice(0, length - 1) + "…" : text;
    }

    visible: player !== null

    BarItem {
        icon: root.playing ? "󰎈" : "󰏤"
        label: BarMode.vertical ? "" : root.title
        maxLabel: Math.max(root.shortest, root.room) - root._besides
        // Grey while paused, but not on top of being dimmed.
        color: root.playing || !root.lit ? Theme.fg : Theme.dim
        tip: root.player ? root.player.identity + "\n" + root.player.trackArtist + " - " + root.player.trackTitle : ""
        onClicked: root.togglePanel("media")
        onRightClicked: root.player.togglePlaying()
        onScrolled: steps => steps > 0 ? root.player.next() : root.player.previous()
    }
}
