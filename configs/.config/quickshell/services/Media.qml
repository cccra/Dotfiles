pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The media players, and the one that the bar and the media panel show: the one that
// plays, else the one that played last, else any that is paused.
Singleton {
    id: root

    // All but playerctld, which repeats whichever player was used last.
    readonly property var players: Mpris.players.values.filter(player => !player.dbusName.endsWith("playerctld"))
    readonly property MprisPlayer current: _playing || (_isPaused(_last) ? _last : players.find(_isPaused)) || null

    readonly property MprisPlayer _playing: players.find(player => player.isPlaying && player.trackTitle) || null
    property MprisPlayer _last: null
    on_PlayingChanged: if (_playing) _last = _playing

    function _isPaused(player: MprisPlayer): bool {
        return player !== null && player.playbackState === MprisPlaybackState.Paused && player.trackTitle !== "";
    }
}
