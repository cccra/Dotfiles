import QtQuick
import Quickshell

// Nextcloud's task lists. Type to add a task to the list shown; words that start with
// @ become its tags, and so do the tags the list is filtered by. Tab changes list.
// Click the circle to complete a task, or again to undo that while the panel is open;
// click the task for its whole title and notes. Thunderbird has the rest.
Panel {
    id: panel
    edge: "left"
    panelWidth: 420

    property string list: "next"
    property var filters: []             // only tasks with all of these tags
    property string expanded: ""         // id
    readonly property bool typed: input.text !== ""

    readonly property var listed: Tasks.all.filter(t => t.list === list)
    readonly property var rows: listed.filter(t => filters.every(f => t.tags.includes(f)))
    // Contexts (@) first, and the most used of each first.
    readonly property var tags: {
        const uses = {};
        for (const t of listed) for (const tag of t.tags) uses[tag] = (uses[tag] || 0) + 1;
        for (const tag of filters) uses[tag] = uses[tag] || 0;
        return Object.keys(uses).sort((a, b) => b.startsWith("@") - a.startsWith("@") || uses[b] - uses[a] || a.localeCompare(b));
    }

    function label(name: string): string { return name[0].toUpperCase() + name.slice(1); }
    function go(name: string) {
        list = name;
        filters = [];
        expanded = "";
        view.positionViewAtBeginning();
    }
    function step(by: int) {
        const n = Tasks.lists.length;
        go(Tasks.lists[(Tasks.lists.indexOf(list) + by + n) % n]);
    }
    function submit() {
        const known = Tasks.all.reduce((tags, t) => tags.concat(t.tags), []);
        const words = input.text.trim().split(/\s+/);
        const typedTags = words.filter(w => /^@\w/.test(w)).map(w => known.find(k => k.toLowerCase() === w.toLowerCase()) || w);
        const title = words.filter(w => !/^@\w/.test(w)).join(" ");
        if (!title) return;
        Tasks.add(list, title, [...new Set([...filters, ...typedTags])]);
        input.clear();
    }
    function dueText(due: string): string {
        const day = new Date(due.slice(0, 10) + "T00:00"), today = new Date(Tasks.today + "T00:00");
        const days = Math.round((day - today) / 86400000);
        const name = days === 0 ? "Today" : days === 1 ? "Tomorrow" : days === -1 ? "Yesterday"
            : Qt.formatDate(day, days > 1 && days < 7 ? "dddd" : day.getFullYear() === today.getFullYear() ? "ddd d MMM" : "d MMM yyyy");
        return [name, due.slice(11)].filter(s => s).join(" ");
    }

    // With the pointer on the bar, keys arrive at the panel instead of the field.
    Keys.forwardTo: [input]
    onShownChanged: {
        if (!shown) return Tasks.settle();
        input.clear();
        expanded = "";
        view.positionViewAtBeginning();
        Tasks.refresh();
        Tasks.sync();
        // The window gives focus to its own item as it opens.
        Qt.callLater(() => input.forceActiveFocus());
    }

    PanelHeader {
        title: panel.label(panel.list) + "  " + Tasks.count(panel.list)
        IconBtn {
            icon: "󰏌"                  // the whole app
            onClicked: { Panels.close(); Panels.run("$HOME/.local/bin/thunderbird-window tasks"); }
        }
        IconBtn {
            icon: "󰑐"
            enabled: !Tasks.syncing
            rotation: Tasks.syncing ? 360 : 0
            RotationAnimation on rotation {
                running: Tasks.syncing
                loops: Animation.Infinite
                from: 0; to: 360; duration: 900
            }
            onClicked: Tasks.sync()
        }
    }

    SwitchBar {
        width: parent.width
        options: Tasks.lists.map(name => ({ name: name, label: panel.label(name) }))
        current: panel.list
        onChosen: name => panel.go(name)
    }

    // ── New task ──
    Rectangle {
        width: parent.width
        height: 36
        radius: Theme.radiusInner
        color: Theme.surface

        Txt {
            id: plus
            x: Theme.cardPad
            anchors.verticalCenter: parent.verticalCenter
            text: "󰐕"
            font.pixelSize: 16
            color: Theme.accent
        }
        TextInput {
            id: input
            anchors.left: plus.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: Theme.cardPad
            anchors.verticalCenter: parent.verticalCenter
            clip: true
            color: Theme.fg
            selectionColor: Theme.fill
            selectedTextColor: Theme.ink
            font.family: Theme.font
            font.pixelSize: 13

            Keys.onPressed: e => {
                if (e.key === Qt.Key_Escape) Panels.close();
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) panel.submit();
                else if (e.key === Qt.Key_Tab) panel.step(1);
                else if (e.key === Qt.Key_Backtab) panel.step(-1);
                else return;
                e.accepted = true;
            }

            Txt {
                visible: input.text === ""
                text: "Add to " + [panel.label(panel.list), ...panel.filters].join(", ")
                color: Theme.dim
                font.pixelSize: 13
            }
        }
    }

    // ── Tags, to filter by ──
    Flow {
        visible: panel.tags.length > 0
        width: parent.width
        spacing: 6
        Repeater {
            model: panel.tags
            Rectangle {
                id: tag
                required property string modelData
                readonly property bool on: panel.filters.includes(modelData)
                width: tagText.implicitWidth + 16
                height: 22
                radius: on ? 7 : height / 2
                color: on ? Theme.fill : tagMouse.containsMouse ? Theme.surfaceHi : Theme.surface
                Txt {
                    id: tagText
                    anchors.centerIn: parent
                    text: tag.modelData
                    textFormat: Text.PlainText
                    font.pixelSize: Theme.small
                    color: tag.on ? Theme.ink : Theme.fg
                }
                MouseArea {
                    id: tagMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        panel.filters = tag.on ? panel.filters.filter(f => f !== tag.modelData) : [...panel.filters, tag.modelData];
                        view.positionViewAtBeginning();
                    }
                }
            }
        }
    }

    Txt {
        visible: Tasks.error !== ""
        width: parent.width
        text: Tasks.error
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        maximumLineCount: 3
        font.pixelSize: Theme.small
        color: Theme.red
    }

    Txt {
        visible: panel.rows.length === 0
        width: parent.width
        height: 60
        horizontalAlignment: Text.AlignHCenter
        text: Tasks.loaded ? "Nothing here" : "Loading…"
        color: Theme.dim
    }

    // ── Tasks ──
    ListView {
        id: view
        visible: count > 0
        width: parent.width
        // Whatever height the screen leaves below the rest.
        height: Math.min(contentHeight, Math.max(160, (panel.screen ? panel.screen.height : 720) - 330))
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // Ids, so that a row stays as it is while its task is read again.
        model: ScriptModel { values: panel.rows.map(t => t.id) }
        Glide { view: view }

        delegate: Rectangle {
            id: row
            required property string modelData
            readonly property var task: Tasks.byId[modelData] || { id: "", title: "", notes: "", tags: [], due: "" }
            readonly property bool done: modelData in Tasks.ticked
            readonly property bool whole: panel.expanded === modelData
            // The tags in use as filters are on every row, so they are left out.
            readonly property string about: task.tags.filter(t => !panel.filters.includes(t)).join("  ·  ")

            width: ListView.view.width
            height: text.implicitHeight + 14
            radius: Theme.radiusInner
            color: whole || rowMouse.containsMouse ? Theme.surface : "transparent"

            MouseArea {
                id: rowMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: panel.expanded = row.whole ? "" : row.modelData
            }
            IconBtn {
                id: tick
                x: 2
                y: 3
                icon: row.done ? "󰄴" : "󰄰"
                onClicked: if (row.task.id) Tasks.toggle(row.task)
            }
            Column {
                id: text
                anchors.left: tick.right
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.rightMargin: Theme.cardPad
                y: 7
                spacing: 3
                Txt {
                    width: parent.width
                    text: row.task.title
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: row.whole ? 20 : 2
                    font.strikeout: row.done
                    color: row.done ? Theme.dim : Theme.fg
                }
                Row {
                    visible: row.task.due !== "" || row.about !== ""
                    width: parent.width
                    spacing: 8
                    Txt {
                        id: due
                        visible: row.task.due !== ""
                        text: visible ? "󰃭 " + panel.dueText(row.task.due) : ""
                        font.pixelSize: Theme.small
                        color: row.done ? Theme.dim : visible && Tasks.isPressing(row.task) ? Theme.red : Theme.accent
                    }
                    Txt {
                        id: about
                        visible: text !== ""
                        width: parent.width - (due.visible ? due.width + parent.spacing : 0)
                        text: row.about
                        textFormat: Text.PlainText
                        font.pixelSize: Theme.small
                        color: Theme.dim
                    }
                }
                Txt {
                    visible: row.whole && text !== ""
                    width: parent.width
                    topPadding: 3
                    text: row.task.notes
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: 30
                    font.pixelSize: 11
                }
            }
        }
    }
}
