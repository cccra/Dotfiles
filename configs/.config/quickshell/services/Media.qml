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

    // A player can take a while to say that it plays or pauses: Spotify needs a third of a
    // second to pause. Until it does, `isPlaying` says what was asked of it.
    function isPlaying(player: MprisPlayer): bool {
        if (!player) return false;
        return _asked && _asked.player === player ? _asked.playing : player.isPlaying;
    }
    function togglePlaying(player: MprisPlayer) {
        if (!player || !player.canTogglePlaying) return;
        const playing = !isPlaying(player);
        _asked = { player: player, playing: playing };
        patience.restart();
        player.isPlaying = playing;
    }

    property var _asked: null            // { player, playing }, until the player answers
    Connections {
        target: root._asked ? root._asked.player : null
        function onIsPlayingChanged() {
            const { player, playing } = root._asked;
            if (player.isPlaying === playing) {
                root._asked = null;
            } else {                     // that answers an earlier press: ask for the last one
                patience.restart();
                player.isPlaying = playing;
            }
        }
    }
    Timer {                              // it does not answer: show what it really does
        id: patience
        interval: 1500
        onTriggered: root._asked = null
    }
}
