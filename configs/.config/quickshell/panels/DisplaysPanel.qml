import QtQuick
import Quickshell
import qs.services
import qs.widgets

// The monitors: where they are, which are on, and how each shows things. Changes wait for
// Apply, and then go back unless they are kept.
Panel {
    id: root

    property string _picked: ""          // an id, or "" for the one that the panel is on
    readonly property var monitor: Displays.get(_picked)
        || Displays.draft.find(monitor => monitor.name === root.screen?.name) || Displays.draft[0] || null

    onShownChanged: {
        if (Displays.trying) return;
        _picked = "";
        if (shown) Displays.check();
        else Displays.reset();
    }

    panelWidth: 454
    typed: Displays.changed || Displays.trying

    Keys.onReturnPressed: Displays.trying ? Displays.keep() : Displays.apply()

    PanelHeader {
        title: "Displays"
        backTo: Displays.trying ? "" : "quick"       // the question whether to keep this comes first
    }

    Column {
        width: parent.width
        spacing: Theme.spacing
        enabled: !Displays.trying
        opacity: Displays.trying ? 0.5 : 1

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

        Choice {
            width: parent.width
            visible: Displays.draft.length > 1
            title: "Primary"             // it has workspace 1
            options: Displays.draft.map(monitor => ({ name: monitor.id, label: monitor.label }))
            current: Displays.draftMain
            onChosen: id => Displays.draftMain = id
        }

        // ── One of them ──
        // The card holds the names together with the settings that they switch between.
        Rectangle {
            width: parent.width
            height: card.height + 2 * Theme.cardPad
            radius: Theme.radiusInner
            color: Theme.surface

            Column {
                id: card
                x: Theme.cardPad
                y: Theme.cardPad
                width: parent.width - 2 * Theme.cardPad
                spacing: Theme.cardPad

                // The map leaves out those that are off or mirror another.
                SwitchBar {
                    width: parent.width
                    visible: Displays.draft.length > 1
                    color: Theme.surfaceHi
                    options: Displays.draft.map(monitor => ({ name: monitor.id, label: monitor.label }))
                    current: root.monitor?.id ?? ""
                    onChosen: id => root._picked = id
                }
                // All of them are here, over each other with one to be seen, so that the panel
                // has room for the tallest and stays as high whichever is picked.
                Item {
                    width: parent.width
                    height: childrenRect.height
                    Repeater {
                        model: ScriptModel { values: Displays.draft.map(monitor => monitor.id) }
                        DisplaySettings {
                            required property string modelData
                            readonly property bool picked: root.monitor?.id === modelData
                            monitorId: modelData
                            width: parent.width
                            enabled: picked
                            opacity: picked ? 1 : 0
                        }
                    }
                }
            }
        }
    }

    // ── Apply, then keep ──
    // It is always there, so that nothing moves with the first change.
    Item {
        width: parent.width
        height: 36
        enabled: usable
        readonly property bool usable: Displays.changed || Displays.trying
        Txt {
            anchors.left: parent.left
            anchors.right: buttons.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: Displays.trying ? "Keep this? Back in " + Displays.secondsLeft + " s" : Displays.changed ? "Not applied yet" : ""
            color: Displays.trying ? Theme.fg : Theme.dim
        }
        Row {
            id: buttons
            anchors.right: parent.right
            spacing: Theme.gap
            opacity: parent.usable ? 1 : 0.35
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
