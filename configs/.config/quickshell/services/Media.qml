pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The media players, and the one that the bar and the media panel show: the one that
// plays, else the one that played last, else any that is paused.
Singleton {
    id: root

    // playerctld repeats whichever player was used last.
    readonly property var players: Mpris.players.values.filter(p => !/playerctld$/.test(p.dbusName))
    readonly property MprisPlayer current: playing || (isPaused(_last) ? _last : players.find(isPaused)) || null

    readonly property MprisPlayer playing: players.find(p => p.isPlaying && p.trackTitle) || null
    property MprisPlayer _last: null
    onPlayingChanged: if (playing) _last = playing
    function isPaused(player: MprisPlayer): bool {
        return player !== null && player.playbackState === MprisPlaybackState.Paused && player.trackTitle !== "";
    }
}
