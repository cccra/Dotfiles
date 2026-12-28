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
// the tags in use as filters. It goes to the top of the list, right below the field, and is
// selected there, so that its pencil or Ctrl + Return adds the details. Ctrl + Return on what is
// still being typed opens that in the editor first.
//
// Click a task to select it, which shows its whole title and notes. The task under the pointer and
// the selected one have a pencil, which opens TaskEditor.qml, to change anything about it or move
// it to another list. So does a right click. Ctrl + click chooses several to change together, and
// Ctrl + A all those shown. Click the circle to complete a task, or again to undo that while the
// panel is open. Nothing else moves until the panel is opened again.
//
// Tab goes to the next list, context or project, and Ctrl + Tab goes to the next button.
//
// Ctrl + F, or the magnifier at the top, searches every list at once, whatever was shown. Work and
// personal tasks stay apart there too: Tab goes from one to the other. Return selects the first
// that is found.
Panel {
    id: root

    // ── What is shown ──
    readonly property var kinds: ["list", "context", "project", "personal"]
    readonly property var kindIcons: ({ list: "󰉹", context: "󰁥", project: "󰉋", personal: "󰀄" })
    property string kind: "list"
    property var picked: ({ list: "next", context: "", project: "", personal: Tasks.personalList })    // the last one shown of each kind
    readonly property bool byTag: kind === "context" || kind === "project"      // and otherwise a list
    property bool searching: false       // through every list, instead of showing one
    property bool searchPersonal: false  // the personal tasks, and otherwise those for work
    property var filters: []             // only tasks with all of these tags
    property string expanded: ""         // the id of the selected task, which is shown whole
    property var chosen: []              // the ids of those to change together
    readonly property var chosenTasks: chosen.map(id => Tasks.byId[id]).filter(task => task && !(task.id in Tasks.ticked))

    // The lists, contexts or projects there are, and the one shown. A tag is gone after
    // its last task.
    readonly property var choices: kind === "list" ? Tasks.lists
        : kind === "personal" ? [Tasks.personalList]
        : Tasks.tagsOf(Tasks.work).filter(tag => tag.startsWith("@") === (kind === "context"))
    readonly property string current: choices.includes(picked[kind]) ? picked[kind] : choices[0] || ""

    readonly property var _pool: kind === "personal" ? Tasks.personal : Tasks.work
    readonly property var foundWork: searching ? Tasks.work.filter(task => Tasks.matches(task, searchField.text)) : []
    readonly property var foundPersonal: searching ? Tasks.personal.filter(task => Tasks.matches(task, searchField.text)) : []
    readonly property var tasksHere: !searching ? _pool.filter(task => belongs(task, current))
        : searchPersonal ? foundPersonal : foundWork
    readonly property var tasks: tasksHere.filter(task => filters.every(tag => task.tags.includes(tag)))
    // The tags that every task shown has, and that a new one gets.
    readonly property var sharedTags: searching || !byTag || !current ? filters : [current, ...filters]

    // The lines of the list: the id of each task, so that a line stays as it is while its
    // task is read again, and the name of a list as a heading. Tasks that were added or came
    // while the panel is open have headings of their own, at the top and at the end, so that the
    // others stay in place.
    readonly property var lines: {
        if (searching ? searchPersonal : !byTag) return tasks.map(task => task.id);
        const lines = [];
        const put = (heading, these) => {
            if (these.length) lines.push(heading, ...these.map(task => task.id));
        };
        const isAdded = task => !searching && Tasks.added.includes(task.id);
        const isArrived = task => Tasks.arrived.includes(task.id);
        put("just added", tasks.filter(isAdded));
        for (const name of Tasks.lists)
            put(name, tasks.filter(task => task.list === name && !isAdded(task) && !isArrived(task)));
        put("new", tasks.filter(isArrived));
        return lines;
    }

    // Whether a task is in this list, or has this tag.
    function belongs(task: var, name: string): bool {
        return byTag ? task.tags.includes(name) : task.list === name;
    }
    function countOf(name: string): int {
        return openIn(_pool.filter(task => belongs(task, name)));
    }
    // How many of these are still to do.
    function openIn(tasks: var): int {
        return tasks.filter(task => !(task.id in Tasks.ticked)).length;
    }
    // The name with that number, which takes as much room when tasks are ticked, so that the
    // names do not move to other lines.
    function counted(name: string): string {
        const most = _pool.filter(task => belongs(task, name)).length;
        return name + "  " + String(countOf(name)).padStart(String(most).length);
    }

    // ── Going elsewhere ──
    function show(newKind: string, name: string) {
        const wasSearching = searching;
        searching = false;
        searchField.clear();
        kind = newKind;
        picked = Object.assign({}, picked, { [newKind]: name });
        filters = [];
        _startOver();
        if (wasSearching) takeKeyboard();
    }
    // Nothing selected or chosen, from the first line.
    function _startOver() {
        expanded = "";
        chosen = [];
        scroll.stop();
        list.positionViewAtBeginning();
    }
    // The one after this one, or before it when `by` is -1, and round again.
    function neighbour(names: var, name: string, by: int): string {
        return names[(names.indexOf(name) + by + names.length) % names.length] || "";
    }
    // Search among the tasks for work or the personal ones, or stop, which goes back to what was
    // shown before.
    function flipSearch() {
        if (searching) return show(kind, current);
        searching = true;
        searchAmong(kind === "personal");
        takeKeyboard();
    }
    function searchAmong(personal: bool) {
        searchPersonal = personal;
        filters = [];
        _startOver();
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
    // Select a new task, at the top. One that was made for another list is shown there, unless
    // something else is going on by now.
    function showAdded(id: string) {
        if (!shown || searching) return;
        if (!lines.includes(id)) {
            if (editor.open || field.text) return;
            _goTo(id);
        }
        expanded = id;
        scroll.stop();
        list.positionViewAtBeginning();
    }
    Connections {
        target: Tasks
        // Later, when it has its line.
        function onLanded(id) { Qt.callLater(root.showAdded, id); }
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
    // With all there is to a new task, for what is typed.
    function editNew() {
        editor.create(target, ...typedTask());
        field.clear();
    }
    function completeChosen() {
        for (const task of chosenTasks) Tasks.toggle(task);
        chosen = [];
    }

    // ── Opening and keys ──
    typed: field.text !== "" || searchField.text !== "" || editor.open || chosen.length > 0
    readonly property TextField typing: searching ? searchField : field
    function takeKeyboard() {
        typing.takeKeyboard();
    }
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
        if (kind === "personal") show("list", picked.list);
        else if (searching) show(kind, current);
        _startOver();
        showAsked();
        Tasks.refresh();
        Tasks.sync();
        // Later, as the window gives focus to its own item when it opens.
        Qt.callLater(takeKeyboard);
    }
    // A task that was found in the launcher.
    function showAsked() {
        const task = Tasks.byId[Tasks.asked];
        Tasks.asked = "";
        if (!task) return;
        _goTo(task.id);
        expanded = task.id;
        list.positionViewAtIndex(lines.indexOf(task.id), ListView.Contain);
    }
    // Show the list that it is in.
    function _goTo(id: string) {
        const name = Tasks.byId[id].list;
        show(name === Tasks.personalList ? "personal" : "list", name);
    }
    // With the pointer on the bar, keys arrive at the panel instead of the field.
    Keys.forwardTo: [editor.open ? editor.typing : typing.input]
    function firstTask(): string {
        return lines.find(line => line.includes("/")) || "";        // the others are headings
    }
    function handleKey(event: var) {
        switch (event.key) {
        case Qt.Key_Escape:
            if (chosen.length) chosen = [];
            else if (searching) flipSearch();
            else Panels.close();
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (event.modifiers & Qt.ControlModifier) {
                if (!searching && field.text.trim()) editNew();
                else if (lines.includes(expanded)) editTask(expanded);
                else if (!searching) editNew();
                else if (tasks.length) editTask(firstTask());
            } else if (!searching) {
                addTask();
            } else if (tasks.length) {
                expanded = firstTask();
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
            } else if (searching) {
                searchAmong(!searchPersonal);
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
            root.takeKeyboard();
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
            title: root.searching ? "Search" : Utils.capitalized(root.current) + "  " + root.countOf(root.current)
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
                icon: "󰍉"
                highlight: root.searching
                onClicked: root.flipSearch()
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

        // ── Searching: in every list, for work or personal ──
        TextField {
            id: searchField
            visible: root.searching
            width: parent.width
            icon: "󰍉"
            placeholder: "Search every " + (root.searchPersonal ? "personal" : "work") + " task"
            onKeyPressed: event => root.handleKey(event)
            onTextChanged: root._startOver()
        }
        SwitchBar {
            visible: root.searching
            width: parent.width
            options: [{ name: "work", label: "Work  " + root.openIn(root.foundWork) },
                      { name: "personal", label: "Personal  " + root.openIn(root.foundPersonal) }]
            current: root.searchPersonal ? "personal" : "work"
            onChosen: name => root.searchAmong(name === "personal")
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
            visible: !root.searching
            width: parent.width
            icon: "󰐕"
            placeholder: "Add to " + [Utils.capitalized(root.target), ...root.sharedTags].join(", ")
            onKeyPressed: event => root.handleKey(event)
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
            SmoothScroll {
                id: scroll
                view: list
            }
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
