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
    // It stops only at the scales that fit, all as far apart: some are too close to tell from
    // each other by how much they are.
    Amount {
        width: parent.width
        usable: root.own && root.scales.length > 1
        title: "Scale"
        to: Math.max(1, root.scales.length - 1)
        value: root.monitor ? Displays.nearest(root.scales, root.monitor.scale) : 0
        reading: Math.round((root.monitor?.scale ?? 1) * 100) + "%"
        onMoved: index => {
            if (root.scales[index] !== root.monitor.scale) Displays.edit(root.monitorId, { scale: root.scales[index] });
        }
    }
    Item {
        width: parent.width
        height: Theme.buttonSize
        enabled: root.own
        opacity: root.own ? 1 : 0.35

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "Rotation"
            color: Theme.dim
        }
        Row {
            x: 84                            // as the settings above
            spacing: Theme.gap
            IconBtn {
                icon: "󰑥"
                color: Theme.surfaceHi
                onClicked: Displays.turn(root.monitorId, -1)
            }
            IconBtn {
                icon: "󰑧"
                color: Theme.surfaceHi
                onClicked: Displays.turn(root.monitorId, 1)
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: ["Not turned", "Turned left", "Upside down", "Turned right"][(root.monitor?.transform ?? 0) % 4]
            }
        }
    }
}
