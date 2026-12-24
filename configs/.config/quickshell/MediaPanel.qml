import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris

// Now-playing card: cover art, seekable progress, transport controls, and a
// switcher when more than one player is running.
//
// Keys: Space plays and pauses, Left and Right seek 5 seconds, P and N change track,
// Up and Down set the volume, and M mutes.
Panel {
    id: panel
    edge: "left"
    panelWidth: 360
    spacing: 18
    topPadding: 6
    bottomPadding: 6

    // playerctld repeats whichever player was used last.
    readonly property var players: Mpris.players.values.filter(p => !/playerctld$/.test(p.dbusName))
    property int index: 0
    readonly property MprisPlayer player: players.length ? players[Math.min(index, players.length - 1)] : null

    // Open on whichever player is currently playing.
    onShownChanged: {
        if (!shown) return;
        for (let i = 0; i < players.length; i++)
            if (players[i].isPlaying) { index = i; return; }
    }

    // MPRIS does not push position updates; poll while visible.
    Timer {
        running: panel.shown && panel.player !== null && panel.player.isPlaying
        interval: 1000
        repeat: true
        onTriggered: panel.player.positionChanged()
    }

    function seekTo(seconds: real) {
        if (player && player.canSeek && player.lengthSupported && player.length > 0)
            player.position = Math.max(0, Math.min(player.length, seconds));
    }
    function seekBy(seconds: real) {
        if (player) seekTo(player.position + seconds);
    }

    Keys.onPressed: e => {
        if (e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return;
        const once = !e.isAutoRepeat;    // holding the key does not repeat it
        switch (e.key) {
        case Qt.Key_Space: if (once && player && player.canTogglePlaying) player.togglePlaying(); break;
        case Qt.Key_N: if (once && player && player.canGoNext) player.next(); break;
        case Qt.Key_P: if (once && player && player.canGoPrevious) player.previous(); break;
        case Qt.Key_M: if (once) Levels.toggleMute(); break;
        case Qt.Key_Left: seekBy(-5); break;
        case Qt.Key_Right: seekBy(5); break;
        case Qt.Key_Up: Levels.nudgeVolume(0.05); break;
        case Qt.Key_Down: Levels.nudgeVolume(-0.05); break;
        default: return;
        }
        e.accepted = true;
    }

    function fmt(s) {
        if (!isFinite(s) || s < 0) return "0:00";
        s = Math.floor(s);
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    Txt {
        visible: panel.player === null
        width: parent.width
        height: 60
        horizontalAlignment: Text.AlignHCenter
        text: "󰝛  Nothing playing"
        color: Theme.dim
    }

    // ── Art + metadata, centred as a pair ──
    Item {
        id: header
        visible: panel.player !== null
        width: parent.width
        height: Math.max(art.height, details.height)

        // The cover, cut to a scalloped shape, turning like a record while it plays.
        Item {
            id: art
            property real turn: 0
            NumberAnimation on turn {
                running: panel.shown
                paused: running && !(panel.player && panel.player.isPlaying)
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 30000
            }
            x: (header.width - width - details.gap - details.width) / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 96
            height: 96
            Cookie {
                id: plate
                anchors.fill: parent
                color: Theme.accentSoft
                rotation: art.turn
            }
            Txt {
                anchors.centerIn: parent
                text: "󰎈"
                font.pixelSize: 36
                color: Theme.accent
                visible: cover.status !== Image.Ready
            }
            Image {
                id: cover
                anchors.fill: parent
                visible: false
                source: panel.player ? panel.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 192
                sourceSize.height: 192
            }
            Item {
                id: mask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.smooth: true
                layer.samples: 4
                layer.textureSize: Qt.size(width * 3, height * 3)   // for a clean edge at any angle
                Cookie { anchors.fill: parent }
            }
            MultiEffect {
                anchors.fill: parent
                rotation: art.turn
                visible: cover.status === Image.Ready
                source: cover
                maskEnabled: true
                maskSource: mask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
        }

        Column {
            id: details
            readonly property int gap: 18
            anchors.left: art.right
            anchors.leftMargin: gap
            anchors.verticalCenter: parent.verticalCenter
            // As wide as its longest line, leaving a margin on both sides of the pair.
            width: Math.min(Math.max(title.implicitWidth, artist.implicitWidth, album.implicitWidth),
                            header.width - art.width - gap - 2 * 18)
            spacing: 3
            Txt {
                id: title
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: panel.player ? (panel.player.trackTitle || "Unknown title") : ""
                font.pixelSize: 15
                font.bold: true
                maximumLineCount: 3
                wrapMode: Text.Wrap
            }
            Txt {
                id: artist
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: panel.player ? panel.player.trackArtist : ""
                color: Theme.accent
                visible: text !== ""
            }
            Txt {
                id: album
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: panel.player ? panel.player.trackAlbum : ""
                color: Theme.dim
                visible: text !== ""
            }
        }
    }

    // ── Progress ──
    Column {
        visible: panel.player !== null && panel.player.lengthSupported && panel.player.length > 0
        width: parent.width
        spacing: 2
        WavyBar {
            width: parent.width
            moving: panel.shown && panel.player !== null && panel.player.isPlaying
            value: panel.player ? panel.player.position / panel.player.length : 0
            onMoved: v => { if (panel.player) panel.seekTo(v * panel.player.length); }
        }
        Item {
            width: parent.width
            height: 14
            Txt { anchors.left: parent.left; text: panel.fmt(panel.player ? panel.player.position : 0); color: Theme.dim; font.pixelSize: 10 }
            Txt { anchors.right: parent.right; text: panel.fmt(panel.player ? panel.player.length : 0); color: Theme.dim; font.pixelSize: 10 }
        }
    }

    // ── Controls ──
    Row {
        visible: panel.player !== null
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 16
        IconBtn {
            anchors.verticalCenter: parent.verticalCenter
            icon: "󰒮"
            size: 36
            enabled: panel.player !== null && panel.player.canGoPrevious
            onClicked: panel.player.previous()
        }
        IconBtn {
            icon: panel.player && panel.player.isPlaying ? "󰏤" : "󰐊"
            size: 52
            square: panel.player !== null && panel.player.isPlaying
            highlight: true
            enabled: panel.player !== null && panel.player.canTogglePlaying
            onClicked: panel.player.togglePlaying()
        }
        IconBtn {
            anchors.verticalCenter: parent.verticalCenter
            icon: "󰒭"
            size: 36
            enabled: panel.player !== null && panel.player.canGoNext
            onClicked: panel.player.next()
        }
    }

    // ── Player switcher ──
    Flow {
        id: switcher
        visible: panel.players.length > 1
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        // As wide as one row of pills, wrapping when that is too much for the card.
        width: Math.min(parent.width, [...children].reduce((sum, c) => c.width > 0 ? sum + c.width + spacing : sum, 0))
        Repeater {
            model: panel.players
            Rectangle {
                required property var modelData
                required property int index
                readonly property bool current: modelData === panel.player
                height: 22
                width: label.width + 16
                radius: 11
                color: current ? Theme.surfaceHi : "transparent"
                border.color: Theme.border
                Txt {
                    id: label
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, 130)
                    text: (modelData.isPlaying ? "󰎈 " : "") + (modelData.trackTitle || modelData.identity)
                    font.pixelSize: 10
                    color: parent.current ? Theme.fg : Theme.dim
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.index = parent.index
                }
            }
        }
    }
}
