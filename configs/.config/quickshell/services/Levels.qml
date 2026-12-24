pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Output volume and brightness, and when to show the readout for them: briefly,
// on the focused monitor, whenever either changes. It stays hidden while quick
// settings or a slider on the bar shows the same level.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink !== null && sink.audio !== null && sink.audio.muted

    property string kind: "volume"       // volume | brightness
    property bool shown: false
    property string sliding: ""          // the level whose slider is out on the bar
    onSlidingChanged: if (sliding === kind) shown = false
    property ShellScreen screen: null
    readonly property bool isVolume: kind === "volume"
    readonly property real value: isVolume ? volume : Sys.brightness
    readonly property string icon: !isVolume ? "󰃠" : muted ? "󰝟" : "󰕾"

    // Levels also "change" while they load at startup and when the output device
    // switches; those are ignored until things settle.
    property bool _armed: false
    onSinkChanged: { _armed = false; armTimer.restart(); }
    Timer {
        id: armTimer
        interval: 800
        running: true
        onTriggered: root._armed = true
    }

    PwObjectTracker { objects: [root.sink] }

    onVolumeChanged: show("volume")
    onMutedChanged: show("volume")
    Connections {
        target: Sys
        function onBrightnessChanged() { root.show("brightness"); }
    }

    function show(what: string) {
        if (!_armed || Panels.active === "quick" || sliding === what) return;
        kind = what;
        if (!shown) screen = Panels.focusedScreen();
        shown = true;
        hideTimer.restart();
    }
    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.shown = false
    }

    function setVolume(v: real) {
        if (sink && sink.audio) sink.audio.volume = Math.max(0, Math.min(1, v));
    }
    function nudgeVolume(delta: real) { setVolume(volume + delta); }
    function toggleMute() {
        if (sink && sink.audio) sink.audio.muted = !sink.audio.muted;
    }
}
