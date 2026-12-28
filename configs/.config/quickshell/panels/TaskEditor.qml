import QtQuick
import qs.services
import qs.widgets

// Everything about a task, to change it or to make a new one. With several tasks it has what
// they can share, and only what is changed here changes in them. Nothing is written until it
// is saved, and the panel can close and open again meanwhile.
Column {
    id: root

    property bool open: false
    property real room: 600              // how high it can get
    signal closed()

    property var tasks: []               // those to change, and none for a new one
    readonly property bool isNew: tasks.length === 0
    readonly property bool several: tasks.length > 1
    readonly property Item typing: _typing       // where the keyboard types

    // ── What there was, and what it becomes ──
    // Undefined is for what differs between several tasks.
    property var _was: ({})
    property var _list
    property var _priority
    property var _day                    // "2026-12-24", or "" for none
    property var _tag: []                // tags to add
    property var _untag: []              // and to take off
    property bool _picking: false        // a day, in the month
    property string _sure: ""            // what the next click or key does for real: "delete" or "leave"

    readonly property string _typedTime: timeField.text.trim()
    readonly property string _time: {
        const parts = _typedTime.match(/^(\d{1,2})[:.]?(\d\d)$/);
        return parts && parts[1] < 24 && parts[2] < 60 ? parts[1].padStart(2, "0") + ":" + parts[2] : "";
    }
    readonly property var _due: _day && _time ? _day + "T" + _time : _day
    readonly property var changes: {
        const now = { list: _list, priority: _priority, due: _due };
        if (!several) {
            now.title = titleBox.text.trim().replace(/\s+/g, " ");
            now.notes = notesBox.text.trim();
        }
        const changes = {};
        for (const field in now) {
            if (now[field] !== undefined && now[field] !== _was[field]) changes[field] = now[field];
        }
        if (_tag.length) changes.tag = _tag;
        if (_untag.length) changes.untag = _untag;
        return changes;
    }
    readonly property bool changed: Object.keys(changes).length > 0 || tagField.text.trim() !== ""
    readonly property bool valid: (several || titleBox.text.trim() !== "")
        && (!_day || !_typedTime || _time !== "")

    // ── Opening ──
    function edit(which: var) {
        const same = value => which.every(task => value(task) === value(which[0])) ? value(which[0]) : undefined;
        _start(which, {
            list: same(task => task.list),
            priority: same(task => task.priority % 10),      // 10 is none, which is written as 0
            due: same(task => task.due),
            title: which[0].title.slice(Tasks.numberOf(which[0].title).length).trim().replace(/\s+/g, " "),
            notes: which[0].notes
        }, []);
        // With the pointer there already, typing goes on at the end.
        titleBox.input.cursorPosition = titleBox.text.length;
    }
    function create(list: string, title: string, tags: var) {
        _start([], { list: list, priority: 0, due: "", title: "", notes: "" }, tags);
        titleBox.text = title;
        titleBox.input.cursorPosition = title.length;
    }
    function _start(which: var, was: var, tags: var) {
        tasks = which;
        _was = was;
        _list = was.list;
        _priority = was.priority;
        _day = was.due === undefined ? undefined : was.due.slice(0, 10);
        _tag = tags;
        _untag = [];
        _picking = false;
        _sure = "";
        titleBox.text = was.title;
        notesBox.text = was.notes;
        timeField.input.text = (was.due || "").slice(11);
        tagField.clear();
        view.contentY = 0;
        open = true;
        Qt.callLater(takeKeyboard);
    }
    function takeKeyboard() {
        if (several) tagField.takeKeyboard();
        else titleBox.takeKeyboard();
    }

    // ── Tags ──
    // Those there are: of work or of the personal list, as those are apart, and of the tasks here.
    readonly property var _tags: {
        const pool = _list === Tasks.personalList ? Tasks.personal : Tasks.work;
        const contexts = Tasks.tagsOf(Tasks.all).filter(tag => tag.startsWith("@"));
        return Tasks.tagsOf(pool, [...contexts, ...[].concat(...tasks.map(task => task.tags)), ..._tag, ..._untag]);
    }
    function _having(tag: string): int {
        return tasks.filter(task => task.tags.includes(tag)).length;
    }
    function _hasTag(tag: string): bool {
        return _tag.includes(tag) || (!isNew && !_untag.includes(tag) && _having(tag) === tasks.length);
    }
    readonly property var _used: _tags.filter(_hasTag)
    // Such as "@Home", or "@Home  2/5" where only some have it.
    function _tagOption(tag: string): var {
        const having = _having(tag);
        const some = having > 0 && having < tasks.length && !_tag.includes(tag) && !_untag.includes(tag);
        return { name: tag, label: some ? tag + "  " + having + "/" + tasks.length : tag };
    }
    function _flipTag(tag: string) {
        const others = tags => tags.filter(other => other !== tag);
        const had = _having(tag);
        if (_hasTag(tag)) {
            _tag = others(_tag);
            if (had) _untag = [...others(_untag), tag];
        } else {
            _untag = others(_untag);
            if (isNew || had < tasks.length) _tag = [...others(_tag), tag];
        }
    }
    function _addTyped() {
        const typed = tagField.text.trim();
        tagField.clear();
        if (!typed) return;
        const tag = Tasks.asKnown(typed);
        if (!_hasTag(tag)) _flipTag(tag);
    }

    // ── The day it is due ──
    readonly property var _days: {
        const monday = Tasks.dayIn((8 - new Date(Tasks.today + "T00:00").getDay()) % 7 || 7);
        const days = [["", "None"], [Tasks.dayIn(0), "Today"], [Tasks.dayIn(1), "Tomorrow"]];
        if (monday !== Tasks.dayIn(1)) days.push([monday, "Monday"]);
        const other = _day && !days.some(([day]) => day === _day);
        return [...days.map(([day, label]) => ({ name: "day " + day, label: label })),
                { name: "pick", label: other ? Tasks.dueText(_day) : "Pick a day" }];
    }
    readonly property string _dayName: {
        if (_day === undefined) return "";
        return _days.some(day => day.name === "day " + _day) ? "day " + _day : "pick";
    }
    function _chooseDay(name: string) {
        if (name === "pick") {
            const shown = new Date((_day || Tasks.today) + "T00:00");
            grid.year = shown.getFullYear();
            grid.month = shown.getMonth();
            _picking = !_picking;
            return;
        }
        _day = name.slice(4);
        _picking = false;
    }

    // ── Leaving ──
    function save() {
        _addTyped();
        if (!valid) return;
        if (isNew) Tasks.create(Object.assign({ list: _list }, changes));
        else if (changed) Tasks.edit(tasks, changes);
        _close();
    }
    // Without saving. What was typed or chosen takes asking twice.
    function leave() {
        if (changed && _sure !== "leave") return _ask("leave");
        _close();
    }
    function remove() {
        if (_sure !== "delete") return _ask("delete");
        Tasks.remove(tasks);
        _close();
    }
    function _close() {
        open = false;
        closed();
    }
    function _ask(what: string) {
        _sure = what;
        unsure.restart();
    }
    Timer {
        id: unsure
        interval: 3000
        onTriggered: root._sure = ""
    }

    // ── Keys ──
    property Item _typing: titleBox.input
    readonly property var _fields: [titleBox, tagField, timeField, notesBox].filter(field => field.visible)
    function handleKey(event: var, field: Item) {
        const isReturn = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
        if (event.key === Qt.Key_Escape) leave();
        else if (isReturn && event.modifiers & Qt.ControlModifier) save();
        else if (isReturn && field === tagField && tagField.text.trim()) _addTyped();
        else if (isReturn && field !== notesBox) save();
        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            const by = event.key === Qt.Key_Tab ? 1 : -1;
            const place = _fields.indexOf(field) + by + _fields.length;
            _fields[place % _fields.length].takeKeyboard();
        } else return;                   // the field gets it
        event.accepted = true;
    }

    spacing: Theme.spacing

    PanelHeader {
        title: root.isNew ? "New task" : root.several ? root.tasks.length + " tasks"
            : Tasks.numberOf(root.tasks[0].title).replace(/[\[\]\s]/g, "") || "Task"
        IconBtn {
            icon: "󰅖"
            onClicked: root.leave()
        }
    }

    Flickable {
        id: view
        width: parent.width
        height: Math.min(contentHeight, Math.max(160, root.room - Theme.buttonSize - 36 - 2 * root.spacing))
        contentHeight: form.height
        clip: true
        interactive: false
        SmoothScroll {
            view: view
            enabled: view.contentHeight > view.height
        }

        Column {
            id: form
            width: view.width
            spacing: 12

            TextBox {
                id: titleBox
                visible: !root.several
                width: parent.width
                maxHeight: 90
                placeholder: "What to do"
                onKeyPressed: event => root.handleKey(event, titleBox)
                input.onActiveFocusChanged: if (input.activeFocus) root._typing = input
            }
            Choice {
                width: parent.width
                title: "List"
                options: [...Tasks.lists, Tasks.personalList].map(name => ({ name: name, label: Utils.capitalized(name) }))
                current: root._list ?? ""
                onChosen: name => root._list = name
            }
            Choice {
                width: parent.width
                title: "Contexts"
                options: root._tags.filter(tag => tag.startsWith("@")).map(root._tagOption)
                used: root._used
                onChosen: name => root._flipTag(name)
            }
            Choice {
                visible: options.length > 0
                width: parent.width
                title: "Projects"
                options: root._tags.filter(tag => !tag.startsWith("@")).map(root._tagOption)
                used: root._used
                onChosen: name => root._flipTag(name)
            }
            TextField {
                id: tagField
                width: parent.width
                icon: "󰓹"
                placeholder: "Another project, or @context"
                onKeyPressed: event => root.handleKey(event, tagField)
                input.onActiveFocusChanged: if (input.activeFocus) root._typing = input
            }
            Choice {
                width: parent.width
                title: "Priority"
                options: [{ name: "none", label: "None" }, { name: "low", label: "Low" },
                          { name: "medium", label: "Medium" }, { name: "high", label: "High" }]
                current: root._priority === undefined ? "" : Tasks.priorityName(root._priority || 10)
                onChosen: name => {
                    if (name !== current) root._priority = { none: 0, low: 9, medium: 5, high: 1 }[name];
                }
            }
            Choice {
                width: parent.width
                title: "Due"
                options: root._days
                current: root._dayName
                onChosen: name => root._chooseDay(name)
            }
            PanelHeader {
                visible: root._picking
                title: Qt.formatDate(new Date(grid.year, grid.month, 1), "MMMM yyyy")
                IconBtn { icon: "󰅁"; onClicked: grid.turn(-1) }
                IconBtn { icon: "󰅂"; onClicked: grid.turn(1) }
            }
            MonthGrid {
                id: grid
                visible: root._picking
                width: parent.width
                year: 2026
                month: 0
                today: new Date(Tasks.today + "T00:00")
                selected: root._day ?? ""
                onChosen: day => {
                    root._day = day;
                    root._picking = false;
                }
                onTurned: months => turn(months)
                function turn(months: int) {
                    const first = new Date(year, month + months, 1);
                    year = first.getFullYear();
                    month = first.getMonth();
                }
            }
            TextField {
                id: timeField
                visible: (root._day ?? "") !== ""
                width: parent.width
                icon: "󰥔"
                placeholder: "Any time, or such as 14:30"
                onKeyPressed: event => root.handleKey(event, timeField)
                input.onActiveFocusChanged: if (input.activeFocus) root._typing = input
                Txt {
                    visible: root._typedTime !== "" && root._time === ""
                    rightPadding: 8
                    text: "Not a time"
                    color: Theme.red
                }
            }
            TextBox {
                id: notesBox
                visible: !root.several
                width: parent.width
                minHeight: 90
                maxHeight: 220
                placeholder: "Notes"
                onKeyPressed: event => root.handleKey(event, notesBox)
                input.onActiveFocusChanged: if (input.activeFocus) root._typing = input
            }
        }
    }

    Item {
        width: parent.width
        height: 36
        TextBtn {
            visible: !root.isNew
            label: root._sure === "delete" ? "Click again to delete" : "Delete"
            onClicked: root.remove()
        }
        Row {
            anchors.right: parent.right
            spacing: Theme.gap
            TextBtn {
                visible: root._sure !== "delete"
                label: root._sure === "leave" ? "Drop the changes?" : "Cancel"
                onClicked: root.leave()
            }
            TextBtn {
                enabled: root.valid && (root.isNew || root.changed)
                opacity: enabled ? 1 : 0.35
                label: root.isNew ? "Add" : "Save"
                highlight: true
                onClicked: root.save()
            }
        }
    }
}
