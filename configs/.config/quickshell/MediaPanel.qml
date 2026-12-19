import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris

// Now-playing card: cover art, seekable progress, transport controls, and a
// switcher when more than one player is running.
Popup {
    id: panel
    name: "media"
    edge: "left"
    panelWidth: 360

    readonly property var players: Mpris.players.values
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

    // ── Art + metadata ──
    Item {
        visible: panel.player !== null
        width: parent.width
        height: 96

        ClippingRectangle {
            id: art
            width: 96
            height: 96
            radius: 8
            color: Theme.surface
            Txt {
                anchors.centerIn: parent
                text: "󰎈"
                font.pixelSize: 36
                color: Theme.dim
                visible: cover.status !== Image.Ready
            }
            Image {
                id: cover
                anchors.fill: parent
                source: panel.player ? panel.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 192
                sourceSize.height: 192
            }
        }

        Column {
            anchors.left: art.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            Txt {
                width: parent.width
                text: panel.player ? (panel.player.trackTitle || "Unknown title") : ""
                font.pixelSize: 15
                font.bold: true
                maximumLineCount: 2
                wrapMode: Text.Wrap
            }
            Txt {
                width: parent.width
                text: panel.player ? panel.player.trackArtist : ""
                color: Theme.accent
            }
            Txt {
                width: parent.width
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
        Slider {
            width: parent.width
            showLabel: false
            value: panel.player ? panel.player.position / panel.player.length : 0
            onMoved: v => { if (panel.player && panel.player.canSeek) panel.player.position = v * panel.player.length; }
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
            size: 48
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
    Row {
        visible: panel.players.length > 1
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        Repeater {
            model: panel.players
            Rectangle {
                required property var modelData
                required property int index
                readonly property bool current: modelData === panel.player
                height: 22
                width: label.implicitWidth + 16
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
