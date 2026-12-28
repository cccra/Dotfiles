import QtQuick
import Quickshell.Services.Mpris
import qs.services
import qs.widgets

// What is playing: the cover, the progress, the controls, and a choice of players when
// there are more.
//
// Keys: Space plays and pauses, Left and Right seek 5 seconds, P and N change track,
// Up and Down set the volume, and M mutes.
Panel {
    id: root

    property MprisPlayer picked: null
    readonly property MprisPlayer player: Media.players.includes(picked) ? picked
        : Media.current || Media.players[0] || null
    readonly property bool playing: Media.isPlaying(player)
    readonly property real position: player ? player.position : 0        // both in seconds
    readonly property real length: player && player.lengthSupported ? player.length : 0

    // Open on the player that the bar shows, and stay on it.
    onShownChanged: if (shown) picked = Media.current

    // Players do not say how far they are by themselves. This looks again.
    Timer {
        running: root.shown && root.playing
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    function seekTo(seconds: real) {
        if (length > 0 && player.canSeek) player.position = Utils.clamp(seconds, 0, length);
    }
    function timeText(seconds: real): string {
        if (!isFinite(seconds) || seconds < 0) return "0:00";
        const whole = Math.floor(seconds);
        return Math.floor(whole / 60) + ":" + String(whole % 60).padStart(2, "0");
    }

    Keys.onPressed: event => {
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return;
        const once = !event.isAutoRepeat;        // holding the key does not repeat it
        switch (event.key) {
        case Qt.Key_Space: if (once) Media.togglePlaying(player); break;
        case Qt.Key_N: if (once && player && player.canGoNext) player.next(); break;
        case Qt.Key_P: if (once && player && player.canGoPrevious) player.previous(); break;
        case Qt.Key_M: if (once) Audio.toggleMute(); break;
        case Qt.Key_Left: seekTo(position - 5); break;
        case Qt.Key_Right: seekTo(position + 5); break;
        case Qt.Key_Up: Audio.changeVolume(0.05, event.isAutoRepeat); break;
        case Qt.Key_Down: Audio.changeVolume(-0.05, event.isAutoRepeat); break;
        default: return;
        }
        event.accepted = true;
    }

    panelWidth: 360
    spacing: 18
    topPadding: 6
    bottomPadding: 6

    EmptyNote {
        visible: root.player === null
        text: "󰝛  Nothing playing"
    }

    // ── The cover and the names, centred together ──
    Item {
        id: header
        readonly property int gap: 18
        visible: root.player !== null
        width: parent.width
        height: Math.max(cover.height, names.height)

        CoverArt {
            id: cover
            x: (header.width - width - header.gap - names.width) / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 96
            height: 96
            source: root.player ? root.player.trackArtUrl : ""
            shown: root.shown
            turning: root.playing
        }
        Column {
            id: names
            anchors.left: cover.right
            anchors.leftMargin: header.gap
            anchors.verticalCenter: parent.verticalCenter
            // As wide as the longest line, leaving a margin on both sides of the pair.
            width: Math.min(Math.max(title.implicitWidth, artist.implicitWidth, album.implicitWidth),
                            header.width - cover.width - header.gap - 2 * 18)
            spacing: 3
            Txt {
                id: title
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: root.player ? root.player.trackTitle || "Unknown title" : ""
                font.pixelSize: 15
                font.bold: true
                maximumLineCount: 3
                wrapMode: Text.Wrap
            }
            Txt {
                id: artist
                visible: text !== ""
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: root.player ? root.player.trackArtist : ""
                color: Theme.accent
            }
            Txt {
                id: album
                visible: text !== ""
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: root.player ? root.player.trackAlbum : ""
                color: Theme.dim
            }
        }
    }

    // ── Progress ──
    Column {
        visible: root.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 2 * 18
        spacing: 2
        WavyBar {
            width: parent.width
            moving: root.shown && root.playing
            value: root.length > 0 ? root.position / root.length : 0
            onMoved: value => root.seekTo(value * root.length)
        }
        Item {
            width: parent.width
            height: 14
            Txt {
                anchors.left: parent.left
                text: root.timeText(root.position)
                font.pixelSize: Theme.fontSmall
                color: Theme.dim
            }
            Txt {
                anchors.right: parent.right
                text: root.timeText(root.length)
                font.pixelSize: Theme.fontSmall
                color: Theme.dim
            }
        }
    }

    // ── Controls ──
    Row {
        visible: root.player !== null
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 16
        IconBtn {
            anchors.verticalCenter: parent.verticalCenter
            icon: "󰒮"
            size: 36
            enabled: root.player !== null && root.player.canGoPrevious
            onClicked: root.player.previous()
        }
        IconBtn {
            icon: root.playing ? "󰏤" : "󰐊"
            size: 52
            square: root.playing
            highlight: true
            enabled: root.player !== null && root.player.canTogglePlaying
            onClicked: Media.togglePlaying(root.player)
        }
        IconBtn {
            anchors.verticalCenter: parent.verticalCenter
            icon: "󰒭"
            size: 36
            enabled: root.player !== null && root.player.canGoNext
            onClicked: root.player.next()
        }
    }

    // ── Players ──
    Flow {
        visible: Media.players.length > 1
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        // As wide as all of them in one line, which wraps when that is too much for the card.
        width: {
            const pills = [...children].filter(child => child.width > 0);
            return Math.min(parent.width, pills.reduce((sum, pill) => sum + pill.width + spacing, 0));
        }
        Repeater {
            model: Media.players
            Rectangle {
                id: pill
                required property MprisPlayer modelData
                readonly property bool inUse: modelData === root.player

                width: label.width + 16
                height: 22
                radius: height / 2
                color: inUse ? Theme.surfaceHi : "transparent"
                border.color: Theme.border
                Txt {
                    id: label
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, 130)
                    text: (Media.isPlaying(pill.modelData) ? "󰎈 " : "") + (pill.modelData.trackTitle || pill.modelData.identity)
                    font.pixelSize: Theme.fontSmall
                    color: pill.inUse ? Theme.fg : Theme.dim
                }
                ClickArea { onClicked: root.picked = pill.modelData }
            }
        }
    }
}
