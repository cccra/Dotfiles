pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// The volume of the speakers and the microphone that are in use, from 0 to 1, and
// whether the sound goes to headphones.
Singleton {
    id: root

    readonly property PwNode speaker: Pipewire.defaultAudioSink
    readonly property real volume: speaker?.audio?.volume ?? 0
    readonly property bool muted: speaker?.audio?.muted ?? false

    // The volume was asked to go up (1) or down (-1) from where it can't. `held` is
    // whether that goes on from the last time, as while a key is held or a wheel turns.
    signal pushed(direction: int, held: bool)

    readonly property PwNode mic: Pipewire.defaultAudioSource
    readonly property real micVolume: mic?.audio?.volume ?? 0
    readonly property bool micMuted: mic?.audio?.muted ?? false

    // PipeWire tells about changes only in what is tracked.
    PwObjectTracker { objects: [root.speaker, root.mic] }

    function setVolume(volume: real) {
        if (speaker?.audio) speaker.audio.volume = Utils.clamp(volume, 0, 1);
    }
    function changeVolume(by: real, held: bool) {
        if (by > 0 ? volume >= 1 : volume <= 0) pushed(Math.sign(by), held);
        else setVolume(volume + by);
    }
    function toggleMute() {
        if (speaker?.audio) speaker.audio.muted = !muted;
    }
    function setMicVolume(volume: real) {
        if (mic?.audio) mic.audio.volume = Utils.clamp(volume, 0, 1);
    }
    function toggleMicMute() {
        if (mic?.audio) mic.audio.muted = !micMuted;
    }

    // ── Headphones ──
    // pactl prints a line at every change in the sound, and those about cards and the
    // default output can mean that headphones were plugged in or out.
    property bool headphones: false

    Process {
        id: listenProcess
        running: true
        command: ["pactl", "subscribe"]
        environment: ({ LC_ALL: "C" })
        stdout: SplitParser {
            onRead: line => { if (/on (card|server) /.test(line)) settle.restart(); }
        }
        onRunningChanged: if (!running) listenAgain.start()
    }
    Timer {
        id: listenAgain
        interval: 5000
        onTriggered: listenProcess.running = true
    }
    // Once at the start, and after each change has settled.
    Timer {
        id: settle
        interval: 200
        running: true
        onTriggered: portProcess.running = true
    }
    Process {
        id: portProcess
        // The port that the default output uses, such as "analog-output-headphones".
        command: ["sh", "-c", "LC_ALL=C pactl -f json list sinks"
            + " | jq -r --arg d \"$(pactl get-default-sink)\" '.[] | select(.name == $d) | .active_port'"]
        stdout: StdioCollector {
            onStreamFinished: root.headphones = /headphone|headset/i.test(text)
        }
    }
}
