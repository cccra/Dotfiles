import QtQuick
import qs.services
import qs.widgets

// The monitors: where they are, which are on, and how each shows things. Changes wait for
// Apply, and then go back unless they are kept.
Panel {
    id: root

    property string _picked: ""          // an id, or "" for the one that the panel is on
    readonly property var monitor: Displays.get(_picked)
        || Displays.draft.find(monitor => monitor.name === root.screen?.name) || Displays.draft[0] || null
    property bool _allSizes: false       // show the small resolutions too

    onShownChanged: {
        if (Displays.trying) return;
        _allSizes = false;
        _picked = "";
        if (shown) Displays.check();
        else Displays.reset();
    }

    panelWidth: 430
    typed: Displays.changed || Displays.trying

    Keys.onReturnPressed: Displays.trying ? Displays.keep() : Displays.apply()

    // A setting: its name, and what there is to choose from.
    component Choice: Item {
        id: choice
        property string title: ""
        property alias options: tags.options
        property alias used: tags.used
        signal chosen(name: string)

        width: parent.width
        height: tags.height
        Txt {
            height: 22
            text: choice.title
            color: Theme.dim
        }
        Tags {
            id: tags
            x: 84
            width: parent.width - x
            onChosen: name => choice.chosen(name)
        }
    }

    PanelHeader { title: "Displays" }

    Column {
        width: parent.width
        spacing: Theme.spacing
        enabled: !Displays.trying
        opacity: enabled ? 1 : 0.5

        SwitchBar {
            width: parent.width
            visible: Displays.draft.length > 1
            options: Displays.presets
            current: Displays.preset
            onChosen: name => Displays.usePreset(name)
        }
        DisplayMap {
            width: parent.width
            height: 150
            picked: root.monitor?.id ?? ""
            onChosen: id => root._picked = id
        }

        // ── One of them ──
        // The map leaves out those that are off or mirror another.
        SwitchBar {
            width: parent.width
            visible: Displays.draft.length > 1
            options: Displays.draft.map(monitor => ({ name: monitor.id, label: monitor.label }))
            current: root.monitor?.id ?? ""
            onChosen: id => root._picked = id
        }
        Row {
            id: tiles
            width: parent.width
            visible: Displays.draft.length > 1
            spacing: Theme.gap
            Tile {
                width: (tiles.width - tiles.spacing) / 2
                icon: on ? "󰍹" : "󰶐"
                label: on ? "On" : "Off"
                detail: !on ? "" : root.monitor.mirrors ? "Mirrors " + Displays.get(root.monitor.mirrors)?.label
                    : Displays.canTurnOff(root.monitor.id) ? root.monitor.name : "The only one"
                on: root.monitor?.on ?? false
                onClicked: Displays.setOn(root.monitor.id, !on)
            }
            Tile {
                width: (tiles.width - tiles.spacing) / 2
                icon: on ? "󰓎" : "󰓒"
                label: "Main"
                detail: on ? "Has workspace 1" : "Give it workspace 1"
                on: root.monitor !== null && Displays.draftMain === root.monitor.id
                onClicked: Displays.draftMain = root.monitor.id
            }
        }
        Column {
            id: settings
            width: parent.width
            spacing: Theme.gap
            visible: root.monitor?.on ?? false

            readonly property var sizes: root.monitor ? Displays.resolutions(root.monitor) : []
            readonly property var size: sizes.find(it => it.width === root.monitor.width && it.height === root.monitor.height) || null

            Choice {
                readonly property int few: 5
                title: "Resolution"
                options: {
                    const shown = settings.sizes.filter((it, index) => root._allSizes || index < few || it === settings.size);
                    const found = shown.map(it => ({ name: it.width + "x" + it.height, label: it.width + "×" + it.height }));
                    return shown.length < settings.sizes.length ? [...found, { name: "all", label: "…" }] : found;
                }
                used: root.monitor ? [root.monitor.width + "x" + root.monitor.height] : []
                onChosen: name => {
                    if (name === "all") {
                        root._allSizes = true;
                        return;
                    }
                    const size = settings.sizes.find(it => it.width + "x" + it.height === name);
                    Displays.setMode(root.monitor.id, size.width, size.height, size.rates[0]);
                }
            }
            Choice {
                title: "Refresh"
                options: (settings.size?.rates ?? []).map(rate => ({ name: String(rate), label: rate + " Hz" }))
                used: root.monitor ? [String(root.monitor.rate)] : []
                onChosen: name => Displays.edit(root.monitor.id, { rate: Number(name) })
            }
            Choice {
                visible: root.monitor?.mirrors === ""
                title: "Scale"
                options: root.monitor ? Displays.scalesFor(root.monitor.width, root.monitor.height)
                    .map(scale => ({ name: scale.toFixed(2), label: Math.round(scale * 100) + "%" })) : []
                used: root.monitor ? [root.monitor.scale.toFixed(2)] : []
                onChosen: name => Displays.edit(root.monitor.id, {
                    scale: Displays.scalesFor(root.monitor.width, root.monitor.height).find(scale => scale.toFixed(2) === name)
                })
            }
            Choice {
                visible: root.monitor?.mirrors === ""
                title: "Rotation"
                options: [0, 1, 2, 3].map(turns => ({ name: String(turns), label: turns * 90 + "°" }))
                used: root.monitor ? [String(root.monitor.transform)] : []
                onChosen: name => Displays.edit(root.monitor.id, { transform: Number(name) })
            }
        }
    }

    // ── Apply, then keep ──
    Item {
        width: parent.width
        height: 36
        visible: Displays.changed || Displays.trying
        Txt {
            anchors.left: parent.left
            anchors.right: buttons.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: Displays.trying ? "Keep this? Back in " + Displays.secondsLeft + " s" : "Not applied yet"
            color: Displays.trying ? Theme.fg : Theme.dim
        }
        Row {
            id: buttons
            anchors.right: parent.right
            spacing: Theme.gap
            TextBtn {
                label: Displays.trying ? "Go back" : "Reset"
                onClicked: Displays.trying ? Displays.goBack() : Displays.reset()
            }
            TextBtn {
                label: Displays.trying ? "Keep" : "Apply"
                highlight: true
                onClicked: Displays.trying ? Displays.keep() : Displays.apply()
            }
        }
    }
}
