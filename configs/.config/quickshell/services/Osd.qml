pragma Singleton
import QtQuick
import Quickshell

// When to show the readout for the volume and the brightness: briefly, on the focused
// monitor, whenever either changes. It stays away while quick settings or a slider on
// the bar shows the same level. windows/OsdCard.qml draws it.
Singleton {
    id: root

    property bool shown: false
    property ShellScreen screen: null
    property string kind: "volume"       // or "brightness"
    readonly property bool isVolume: kind === "volume"
    readonly property bool muted: isVolume && Audio.muted
    readonly property real level: isVolume ? Audio.volume : Brightness.value
    readonly property string icon: !isVolume ? "󰃠" : muted ? "󰝟" : "󰕾"

    property string sliding: ""          // the kind whose slider is out on the bar
    onSlidingChanged: if (sliding === kind) shown = false

    function show(what: string) {
        if (!_ready || Panels.active === "quick" || sliding === what) return;
        kind = what;
        if (!shown) screen = Panels.focusedScreen();
        shown = true;
        hiding.restart();
    }
    Timer {
        id: hiding
        interval: 1500
        onTriggered: root.shown = false
    }

    Connections {
        target: Audio
        function onVolumeChanged() { root._volumeChanged(); }
        function onMutedChanged() { root._volumeChanged(); }
        function onSpeakerChanged() { root._settle(); }
    }
    Connections {
        target: Brightness
        function onValueChanged() { root.show("brightness"); }
    }

    // The levels also "change" as they are first read, and when the sound moves to
    // another output. Those changes are ignored until things settle.
    property bool _ready: false
    property var _speaker: null          // the output that the last volume was of
    function _settle() {
        _speaker = Audio.speaker;
        _ready = false;
        settling.restart();
    }
    function _volumeChanged() {
        // The volume of a new output can be told before the output itself.
        if (Audio.speaker === _speaker) show("volume");
        else _settle();
    }
    Timer {
        id: settling
        interval: 800
        running: true
        onTriggered: root._ready = true
    }
}
