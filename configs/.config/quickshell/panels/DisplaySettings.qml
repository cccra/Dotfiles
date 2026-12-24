import QtQuick
import qs.services
import qs.widgets

// The settings of one monitor: whether it is on, and its resolution, refresh rate, scale and rotation.
Column {
    id: root

    property string monitorId: ""
    readonly property var monitor: Displays.get(monitorId)
    readonly property var sizes: monitor ? Displays.resolutions(monitor) : []
    readonly property var size: sizes.find(it => it.width === monitor.width && it.height === monitor.height) || null
    readonly property var scales: monitor ? Displays.scalesFor(monitor.width, monitor.height) : []
    readonly property bool on: monitor?.on ?? false
    readonly property bool own: on && monitor.mirrors === ""     // it does not mirror another, and take its place and shape
    property bool allSizes: false        // show the small resolutions too

    spacing: Theme.gap

    Choice {
        width: parent.width
        onCard: true
        visible: Displays.draft.length > 1
        title: "Screen"
        // The last one stays on.
        options: {
            const source = Displays.get(root.monitor?.mirrors ?? "");
            const on = { name: "on", label: source ? "Mirrors " + source.label : "On" };
            return Displays.canTurnOff(root.monitorId) ? [on, { name: "off", label: "Off" }] : [on];
        }
        current: root.on ? "on" : "off"
        onChosen: name => Displays.setOn(root.monitorId, name === "on")
    }
    Choice {
        readonly property int few: 5
        width: parent.width
        onCard: true
        usable: root.on
        title: "Resolution"
        options: {
            const shown = root.sizes.filter((it, index) => root.allSizes || index < few || it === root.size);
            const found = shown.map(it => ({ name: it.width + "x" + it.height, label: it.width + "×" + it.height }));
            return shown.length < root.sizes.length ? [...found, { name: "all", label: "…" }] : found;
        }
        current: root.monitor ? root.monitor.width + "x" + root.monitor.height : ""
        onChosen: name => {
            if (name === "all") {
                root.allSizes = true;
                return;
            }
            const size = root.sizes.find(it => it.width + "x" + it.height === name);
            Displays.setMode(root.monitorId, size.width, size.height, size.rates[0]);
        }
    }
    Choice {
        width: parent.width
        onCard: true
        usable: root.on
        title: "Rate (Hz)"               // the unit is here so that the rates fit on a line
        options: (root.size?.rates ?? []).map(rate => ({ name: String(rate), label: String(rate) }))
        current: root.monitor ? String(root.monitor.rate) : ""
        onChosen: name => Displays.edit(root.monitorId, { rate: Number(name) })
    }
    Choice {
        width: parent.width
        onCard: true
        usable: root.own
        title: "Scale"
        options: root.scales.map(scale => ({ name: scale.toFixed(2), label: Math.round(scale * 100) + "%" }))
        current: root.monitor ? root.monitor.scale.toFixed(2) : ""
        onChosen: name => Displays.edit(root.monitorId, { scale: root.scales.find(scale => scale.toFixed(2) === name) })
    }
    Choice {
        width: parent.width
        onCard: true
        usable: root.own
        title: "Rotation"
        options: [0, 1, 2, 3].map(turns => ({ name: String(turns), label: turns * 90 + "°" }))
        current: root.monitor ? String(root.monitor.transform) : ""
        onChosen: name => Displays.edit(root.monitorId, { transform: Number(name) })
    }
}
