import QtQuick
import Quickshell
import qs.services
import qs.widgets

// Nextcloud's tasks, by list, by context (tags that start with @) or by project (the
// other tags). A context or a project has its tasks from every list, under the name of
// each. Type to add a task to what is shown; words that start with @ become its tags,
// and so do the tags in use as filters. Tab goes to the next list, context or project,
// and Ctrl + Tab changes between the three. Click the circle to complete a task, or
// again to undo that while the panel is open; click the task for its whole title and
// notes. Planify has the rest.
Panel {
    id: panel
    edge: "left"
    panelWidth: 470

    readonly property var kinds: ["list", "context", "project"]
    property string by: "list"
    property var picked: ({ list: "next", context: "", project: "" })   // the last one shown of each
    property var filters: []             // only tasks with all of these tags
    property string expanded: ""         // id
    readonly property bool typed: input.text !== ""

    // What there is to show, and the one shown. A tag is gone after its last task.
    readonly property var choices: by === "list" ? Tasks.lists : tagsOf(Tasks.all).filter(t => t.startsWith("@") === (by === "context"))
    readonly property string current: choices.includes(picked[by]) ? picked[by] : choices[0] || ""
    readonly property string target: by === "list" ? current : "next"      // where new tasks go

    readonly property var listed: Tasks.all.filter(t => holds(current, t))
    readonly property var rows: listed.filter(t => filters.every(f => t.tags.includes(f)))
    readonly property var tags: tagsOf(listed, filters).filter(t => t !== current)
    // Ids, so that a row stays as it is while its task is read again. The name of a
    // list, which has no slash, is a heading.
    readonly property var lines: by === "list" ? rows.map(t => t.id) : [].concat(...Tasks.lists.map(name => {
        const ids = rows.filter(t => t.list === name).map(t => t.id);
        return ids.length ? [name, ...ids] : [];
    }))

    function holds(name: string, task: var): bool { return by === "list" ? task.list === name : task.tags.includes(name); }
    function count(name: string): int { return Tasks.all.filter(t => holds(name, t) && !(t.id in Tasks.ticked)).length; }
    // Contexts first, and the most used of each first.
    function tagsOf(tasks: var, others = []): var {
        const uses = {};
        for (const t of tasks) for (const tag of t.tags) uses[tag] = (uses[tag] || 0) + 1;
        for (const tag of others) uses[tag] = uses[tag] || 0;
        return Object.keys(uses).sort((a, b) => b.startsWith("@") - a.startsWith("@") || uses[b] - uses[a] || a.localeCompare(b));
    }

    function label(name: string): string { return name.charAt(0).toUpperCase() + name.slice(1); }
    function go(kind: string, name: string) {
        by = kind;
        picked = Object.assign({}, picked, { [kind]: name });
        filters = [];
        expanded = "";
        view.positionViewAtBeginning();
    }
    function after(names: var, name: string, by: int): string { return names[(names.indexOf(name) + by + names.length) % names.length] || ""; }
    function step(by: int) { go(panel.by, after(choices, current, by)); }
    function turn(by: int) {
        const kind = after(kinds, panel.by, by);
        go(kind, picked[kind]);
    }
    function submit() {
        const known = Tasks.all.reduce((tags, t) => tags.concat(t.tags), []);
        const words = input.text.trim().split(/\s+/);
        const typedTags = words.filter(w => /^@\w/.test(w)).map(w => known.find(k => k.toLowerCase() === w.toLowerCase()) || w);
        const title = words.filter(w => !/^@\w/.test(w)).join(" ");
        if (!title) return;
        Tasks.add(target, title, [...new Set([...shownTags, ...typedTags])]);
        input.clear();
    }
    // On every task shown, and on the ones added.
    readonly property var shownTags: by === "list" || !current ? filters : [current, ...filters]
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
        title: panel.label(panel.current) + "  " + panel.count(panel.current)
        Repeater {
            model: panel.kinds
            IconBtn {
                required property string modelData
                icon: ({ list: "󰉹", context: "󰁥", project: "󰉋" })[modelData]
                highlight: panel.by === modelData
                onClicked: panel.go(modelData, panel.picked[modelData])
            }
        }
        IconBtn {
            icon: "󰏌"                  // the whole app
            onClicked: { Panels.close(); Commands.tasksApp(); }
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
        visible: panel.by === "list"
        width: parent.width
        fitted: true
        options: Tasks.lists.map(name => ({ name: name, label: panel.label(name) }))
        current: panel.current
        onChosen: name => panel.go("list", name)
    }
    Tags {
        visible: panel.by !== "list" && options.length > 0
        width: parent.width
        options: panel.by === "list" ? [] : panel.choices.map(name => ({ name: name, label: name + "  " + panel.count(name) }))
        used: [panel.current]
        onChosen: name => panel.go(panel.by, name)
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
                else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) {
                    const by = e.key === Qt.Key_Tab ? 1 : -1;
                    if (e.modifiers & Qt.ControlModifier) panel.turn(by);
                    else panel.step(by);
                }
                else return;
                e.accepted = true;
            }

            Txt {
                visible: input.text === ""
                text: "Add to " + [panel.label(panel.target), ...panel.shownTags].join(", ")
                color: Theme.dim
                font.pixelSize: 13
            }
        }
    }

    // ── Tags, to filter by ──
    Tags {
        visible: options.length > 0
        width: parent.width
        options: panel.tags.map(name => ({ name: name, label: name }))
        used: panel.filters
        onChosen: name => {
            panel.filters = panel.filters.includes(name) ? panel.filters.filter(f => f !== name) : [...panel.filters, name];
            view.positionViewAtBeginning();
        }
    }

    Txt {
        visible: Tasks.error !== ""
        width: parent.width
        text: Tasks.error
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        maximumLineCount: 3
        font.pixelSize: Theme.fontSmall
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
        height: Math.min(contentHeight, Math.max(160, (panel.screen ? panel.screen.height : 720) - y - 110))
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: panel.lines }
        SmoothScroll { view: view }

        delegate: Rectangle {
            id: row
            required property string modelData
            readonly property var task: Tasks.byId[modelData] || { id: "", title: "", notes: "", tags: [], due: "" }
            readonly property bool heading: !modelData.includes("/")
            readonly property bool done: modelData in Tasks.ticked
            readonly property bool whole: panel.expanded === modelData
            readonly property string about: task.tags.filter(t => !panel.shownTags.includes(t)).join("  ·  ")

            width: ListView.view.width
            height: heading ? 30 : text.implicitHeight + 14
            radius: Theme.radiusInner
            color: !heading && (whole || rowMouse.containsMouse) ? Theme.surface : "transparent"

            Txt {
                visible: row.heading
                x: Theme.cardPad
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 5
                text: panel.label(row.modelData)
                font.pixelSize: Theme.fontSmall
                font.bold: true
                color: Theme.accent
            }

            MouseArea {
                id: rowMouse
                visible: !row.heading
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: panel.expanded = row.whole ? "" : row.modelData
            }
            IconBtn {
                id: tick
                visible: !row.heading
                x: 2
                y: 3
                icon: row.done ? "󰄴" : "󰄰"
                onClicked: if (row.task.id) Tasks.toggle(row.task)
            }
            Column {
                id: text
                visible: !row.heading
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
                        font.pixelSize: Theme.fontSmall
                        color: row.done ? Theme.dim : visible && Tasks.isPressing(row.task) ? Theme.red : Theme.accent
                    }
                    Txt {
                        id: about
                        visible: text !== ""
                        width: parent.width - (due.visible ? due.width + parent.spacing : 0)
                        text: row.about
                        textFormat: Text.PlainText
                        font.pixelSize: Theme.fontSmall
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
