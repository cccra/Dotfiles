pragma Singleton
import QtQuick
import Quickshell

// When to show the readout for the volume and the brightness: briefly, on the focused
// monitor, whenever either changes or is asked to go past its end. It stays away while quick
// settings or a slider on the bar shows the same level. windows/OsdCard.qml draws it.
Singleton {
    id: root

    property bool shown: false
    property ShellScreen screen: null
    property string kind: "volume"       // or "brightness" or "dnd"
    readonly property bool isSwitch: kind === "dnd"      // on or off, with no level between
    readonly property bool muted: kind === "volume" ? Audio.muted : isSwitch && !Notifs.dnd     // in grey
    readonly property real level: kind === "volume" ? Audio.volume : isSwitch ? Number(Notifs.dnd) : Brightness.value
    readonly property string icon: {
        if (isSwitch) return Notifs.dnd ? "󰂛" : "󰂚";
        return kind === "brightness" ? "󰃠" : muted ? "󰝟" : "󰕾";
    }

    property string sliding: ""          // the kind whose slider is out on the bar
    onSlidingChanged: if (sliding === kind) shown = false

    // The level that shows was asked to go up (1) or down (-1) from where it can't.
    signal pushed(direction: int, held: bool)
    function _push(what: string, direction: int, held: bool) {
        show(what);
        if (shown && kind === what) pushed(direction, held);
    }

    function show(what: string) {
        if (!_ready && what !== "dnd" || Panels.active === "quick" || sliding === what) return;
        kind = what;
        if (!shown) screen = Panels.focusedScreen();
        shown = true;
        hiding.restart();
    }
    // Do not disturb, switched by a key or the launcher. They don't show its state themselves,
    // as the bell and the panels do, so the readout says it.
    function flipDnd() {
        Notifs.toggleDnd();
        if (Panels.active !== "notifications") show("dnd");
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
        function onPushed(direction: int, held: bool) { root._push("volume", direction, held); }
    }
    Connections {
        target: Brightness
        function onValueChanged() { root.show("brightness"); }
        function onPushed(direction: int, held: bool) { root._push("brightness", direction, held); }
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
