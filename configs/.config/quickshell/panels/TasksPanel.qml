import QtQuick
import Quickshell
import qs.services
import qs.widgets

// Nextcloud's tasks, by list, by context (tags that start with @) or by project (the
// other tags). A context or a project has its tasks from every list, under the name of
// each. The personal list is apart from all of these, behind its own button, and the panel
// never opens on it by itself. services/Tasks.qml reads and changes them, and Planify has
// the rest.
//
// Type to add a task to what is shown. Words that start with @ become its tags, and so do
// the tags in use as filters. Tab goes to the next list, context or project, and
// Ctrl + Tab goes to the next button. Click the circle to complete a task, or again to
// undo that while the panel is open. Nothing moves until the panel is opened again, and new
// tasks come last until then. Click the task for its whole title and notes.
//
// A right click on a task, or its pencil, opens it in TaskEditor.qml, to change anything about
// it or move it to another list. Ctrl + click chooses several to change together, and Ctrl + A
// all those shown. Ctrl + Return opens what is typed as a new task there.
//
// Ctrl + F, or the magnifier in the field, searches every list for what is typed, or the personal
// one from there. Return shows the first that is found whole, and Ctrl + Return opens it to edit.
Panel {
    id: root

    // ── What is shown ──
    readonly property var kinds: ["list", "context", "project", "personal"]
    readonly property var kindIcons: ({ list: "󰉹", context: "󰁥", project: "󰉋", personal: "󰀄" })
    property string kind: "list"
    property var picked: ({ list: "next", context: "", project: "", personal: Tasks.personalList })    // the last one shown of each kind
    readonly property bool byTag: kind === "context" || kind === "project"      // and otherwise a list
    property bool searching: false       // the field is for finding tasks, in any list
    property var filters: []             // only tasks with all of these tags
    property string expanded: ""         // the id of the task shown whole
    property var chosen: []              // the ids of those to change together
    readonly property var chosenTasks: chosen.map(id => Tasks.byId[id]).filter(task => task && !(task.id in Tasks.ticked))

    // The lists, contexts or projects there are, and the one shown. A tag is gone after
    // its last task.
    readonly property var choices: kind === "list" ? Tasks.lists
        : kind === "personal" ? [Tasks.personalList]
        : Tasks.tagsOf(Tasks.work).filter(tag => tag.startsWith("@") === (kind === "context"))
    readonly property string current: choices.includes(picked[kind]) ? picked[kind] : choices[0] || ""

    readonly property var _pool: kind === "personal" ? Tasks.personal : Tasks.work
    readonly property var tasksHere: _pool.filter(task => searching ? Tasks.matches(task, field.text) : belongs(task, current))
    readonly property var tasks: tasksHere.filter(task => filters.every(tag => task.tags.includes(tag)))
    // The tags that every task shown has, and that a new one gets.
    readonly property var sharedTags: searching || !byTag || !current ? filters : [current, ...filters]

    // The lines of the list: the id of each task, so that a line stays as it is while its
    // task is read again, and the name of a list as a heading. Tasks that came while the
    // panel is open have a heading of their own at the end, so that the others stay in place.
    readonly property var lines: {
        if (searching ? kind === "personal" : !byTag) return tasks.map(task => task.id);
        const lines = [];
        for (const name of Tasks.lists) {
            const ids = tasks.filter(task => task.list === name && !Tasks.arrived.includes(task.id)).map(task => task.id);
            if (ids.length) lines.push(name, ...ids);
        }
        const arrived = tasks.filter(task => Tasks.arrived.includes(task.id)).map(task => task.id);
        if (arrived.length) lines.push("new", ...arrived);
        return lines;
    }

    // Whether a task is in this list, or has this tag.
    function belongs(task: var, name: string): bool {
        return byTag ? task.tags.includes(name) : task.list === name;
    }
    function countOf(name: string): int {
        return _pool.filter(task => belongs(task, name) && !(task.id in Tasks.ticked)).length;
    }
    // The name with that number, which takes as much room when tasks are ticked, so that the
    // names do not move to other lines.
    function counted(name: string): string {
        const most = _pool.filter(task => belongs(task, name)).length;
        return name + "  " + String(countOf(name)).padStart(String(most).length);
    }

    // ── Going elsewhere ──
    function show(newKind: string, name: string) {
        if (searching) field.clear();
        searching = false;
        kind = newKind;
        picked = Object.assign({}, picked, { [newKind]: name });
        filters = [];
        expanded = "";
        chosen = [];
        list.positionViewAtBeginning();
    }
    // The one after this one, or before it when `by` is -1, and round again.
    function neighbour(names: var, name: string, by: int): string {
        return names[(names.indexOf(name) + by + names.length) % names.length] || "";
    }
    // Start with what is typed already, or stop.
    function flipSearch() {
        if (searching) return show(kind, current);
        filters = [];
        expanded = "";
        chosen = [];
        searching = true;
        list.positionViewAtBeginning();
        field.takeKeyboard();
    }
    function toggleFilter(tag: string) {
        chosen = [];
        filters = filters.includes(tag) ? filters.filter(other => other !== tag) : [...filters, tag];
        list.positionViewAtBeginning();
    }

    // ── Adding ──
    readonly property string target: byTag ? "next" : current      // the list for new tasks
    // What is typed, as [title, tags].
    function typedTask(): var {
        const words = field.text.trim().split(/\s+/);
        const isTag = word => /^@\w/.test(word);
        const title = words.filter(word => !isTag(word)).join(" ");
        return [title, [...new Set([...sharedTags, ...words.filter(isTag).map(Tasks.asKnown)])]];
    }
    function addTask() {
        const [title, tags] = typedTask();
        if (!title) return;
        Tasks.add(target, title, tags);
        field.clear();
    }

    // ── Changing ──
    function flipChosen(id: string) {
        if (id in Tasks.ticked) return;
        chosen = chosen.includes(id) ? chosen.filter(other => other !== id) : [...chosen, id];
    }
    // This task, or all of the chosen ones if it is one of them.
    function editTask(id: string) {
        if (id in Tasks.ticked || !Tasks.byId[id]) return;
        editor.edit(chosen.includes(id) ? chosenTasks : [Tasks.byId[id]]);
    }
    function editNew() {
        editor.create(target, ...typedTask());
        field.clear();
    }
    function completeChosen() {
        for (const task of chosenTasks) Tasks.toggle(task);
        chosen = [];
    }

    // ── Opening and keys ──
    typed: field.text !== "" || editor.open || chosen.length > 0
    onShownChanged: {
        if (!shown) return;
        // Changes that are not saved yet are still there.
        if (editor.open && editor.changed) {
            Tasks.refresh();
            Tasks.sync();
            Qt.callLater(editor.takeKeyboard);
            return;
        }
        editor.open = false;
        field.clear();
        expanded = "";
        chosen = [];
        if (kind === "personal") show("list", picked.list);
        else if (searching) show(kind, current);
        list.positionViewAtBeginning();
        showAsked();
        Tasks.refresh();
        Tasks.sync();
        // Later, as the window gives focus to its own item when it opens.
        Qt.callLater(field.takeKeyboard);
    }
    // A task that was found in the launcher.
    function showAsked() {
        const task = Tasks.byId[Tasks.asked];
        Tasks.asked = "";
        if (!task) return;
        show(task.list === Tasks.personalList ? "personal" : "list", task.list);
        expanded = task.id;
        list.positionViewAtIndex(lines.indexOf(task.id), ListView.Contain);
    }
    // With the pointer on the bar, keys arrive at the panel instead of the field.
    Keys.forwardTo: [editor.open ? editor.typing : field.input]
    function handleKey(event: var) {
        switch (event.key) {
        case Qt.Key_Escape:
            if (chosen.length) chosen = [];
            else if (searching) flipSearch();
            else Panels.close();
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (searching) {
                const first = lines.find(line => line.includes("/"));       // the others are headings
                if (!first) break;
                if (event.modifiers & Qt.ControlModifier) editTask(first);
                else expanded = first;
            } else if (event.modifiers & Qt.ControlModifier) {
                editNew();
            } else {
                addTask();
            }
            break;
        case Qt.Key_F:
            if (!(event.modifiers & Qt.ControlModifier)) return;
            flipSearch();
            break;
        case Qt.Key_A:
            if (!(event.modifiers & Qt.ControlModifier) || field.text && !searching) return;
            chosen = tasks.filter(task => !(task.id in Tasks.ticked)).map(task => task.id);
            break;
        case Qt.Key_Tab:
        case Qt.Key_Backtab: {           // Shift + Tab
            const by = event.key === Qt.Key_Tab ? 1 : -1;
            if (event.modifiers & Qt.ControlModifier) {
                const next = neighbour(kinds, kind, by);
                show(next, picked[next]);
            } else {
                show(kind, neighbour(choices, current, by));
            }
            break;
        }
        default:
            return;                      // the field gets it
        }
        event.accepted = true;
    }

    panelWidth: 470

    TaskEditor {
        id: editor
        visible: open
        width: parent.width
        room: root.screenHeight - 110
        onClosed: {
            root.chosen = [];
            root.showAsked();
            field.takeKeyboard();
        }
    }

    Column {
        visible: !editor.open
        width: parent.width
        spacing: root.spacing

        PanelHeader {
            visible: root.chosen.length > 0
            title: root.chosenTasks.length + " chosen"
            IconBtn {
                icon: "󰏫"
                enabled: root.chosenTasks.length > 0
                onClicked: editor.edit(root.chosenTasks)
            }
            IconBtn {
                icon: "󰄬"
                enabled: root.chosenTasks.length > 0
                onClicked: root.completeChosen()
            }
            IconBtn {
                icon: "󰅖"
                onClicked: root.chosen = []
            }
        }
        PanelHeader {
            visible: root.chosen.length === 0
            title: root.searching ? "Found  " + root.tasks.length
                : Utils.capitalized(root.current) + "  " + root.countOf(root.current)
            Repeater {
                model: root.kinds
                IconBtn {
                    required property string modelData
                    icon: root.kindIcons[modelData]
                    highlight: root.kind === modelData && !root.searching
                    onClicked: root.show(modelData, root.picked[modelData])
                }
            }
            IconBtn {
                icon: "󰏌"                    // the whole app
                onClicked: {
                    Panels.close();
                    Commands.tasksApp();
                }
            }
            SyncBtn {
                syncing: Tasks.syncing
                onClicked: Tasks.sync()
            }
        }

        // ── Lists, or contexts, or projects. The personal list has none. ──
        SwitchBar {
            visible: root.kind === "list" && !root.searching
            width: parent.width
            fitted: true
            options: Tasks.lists.map(name => ({ name: name, label: Utils.capitalized(name) }))
            current: root.current
            onChosen: name => root.show("list", name)
        }
        Tags {
            visible: root.byTag && !root.searching && options.length > 0
            width: parent.width
            options: root.byTag ? root.choices.map(name => ({ name: name, label: root.counted(name) })) : []
            used: [root.current]
            onChosen: name => root.show(root.kind, name)
        }

        TextField {
            id: field
            width: parent.width
            icon: root.searching ? "󰍉" : "󰐕"
            placeholder: root.searching ? "Search the " + (root.kind === "personal" ? "personal" : "work") + " tasks"
                : "Add to " + [Utils.capitalized(root.target), ...root.sharedTags].join(", ")
            onKeyPressed: event => root.handleKey(event)
            onTextChanged: {
                if (!root.searching) return;
                root.chosen = [];
                root.expanded = "";
                list.positionViewAtBeginning();
            }
            IconBtn {
                icon: root.searching ? "󰅖" : "󰍉"
                onClicked: root.flipSearch()
            }
            IconBtn {
                visible: !root.searching
                icon: "󰏫"                // all there is to a new task
                onClicked: root.editNew()
            }
        }

        // ── Tags to filter by ──
        Tags {
            visible: options.length > 0
            width: parent.width
            options: Tasks.tagsOf(root.tasksHere, root.filters)
                .filter(tag => root.searching || tag !== root.current)
                .map(tag => ({ name: tag, label: tag }))
            used: root.filters
            onChosen: name => root.toggleFilter(name)
        }

        EmptyNote {
            visible: root.tasks.length === 0
            text: !Tasks.loaded ? "Loading…" : root.searching ? "Nothing found" : "Nothing here"
        }

        ListView {
            id: list
            visible: count > 0
            width: parent.width
            // Whatever height the screen leaves below the rest.
            height: Math.min(contentHeight, Math.max(160, root.screenHeight - y - 110 - below))
            readonly property real below: error.visible ? error.height + root.spacing : 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: root.lines }
            delegate: TaskRow {
                width: list.width
                expanded: root.expanded === modelData
                sharedTags: root.sharedTags
                chosen: root.chosen.includes(modelData)
                onClicked: root.expanded = expanded ? "" : modelData
                onChooseAsked: root.flipChosen(modelData)
                onEditAsked: root.editTask(modelData)
            }
            SmoothScroll { view: list }
        }

        // Below the list, which it would otherwise push down.
        Txt {
            id: error
            visible: text !== ""
            width: parent.width
            text: Tasks.error
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 3
            font.pixelSize: Theme.fontSmall
            color: Theme.red
        }
    }
}
