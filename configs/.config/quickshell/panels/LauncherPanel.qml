import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.widgets

// Starts apps, opens panels and does things such as switching Bluetooth, from the bottom of
// the screen. Type to search: the best match is the one just above the search field, which
// stays in place as the list changes length.
// services/Apps.qml finds them, and remembers which are used most and which are hidden.
// services/Actions.qml has the panels and switches, and services/Finds.qml the files, tasks,
// events and pages, with the tags, such as !f, that narrow a search to one of these.
//
// Keys: Return starts the selected one, and those that end the session ask for it twice.
// Up and Down, Tab, or Ctrl with J/K or N/P move the selection. Ctrl + H, or the eye on the
// selected one, hides it. Ctrl + Shift + H, or the eye in the search field, includes the
// hidden ones, where the same shows one again.
Panel {
    id: root

    property bool showingHidden: false   // including the hidden ones
    property int selected: 0             // its place in the results
    onSelectedChanged: armed = ""
    property string armed: ""            // the id of the action that waits for a second press
    readonly property var tag: Finds.read(field.text).tag    // that the search is narrowed to
    // Worked out by the functions below instead of a binding, so that starting an app does
    // not reorder them while the panel closes.
    property var results: []
    property var _ids: []                // of the results, which outlast the apps themselves
    onResultsChanged: _ids = results.map(Apps.idOf)

    // ── The list ──
    // Search again, from the top.
    function search() {
        results = Apps.search(field.text, showingHidden);
        selected = 0;
        armed = "";
        scroll.stop();
        list.positionViewAtBeginning();
    }
    function moveSelection(by: int) {
        if (!results.length) return;
        selected = (selected + by + results.length) % results.length;
        // The row beyond it stays in view too. From more than a row away the list jumps
        // closer, to keep up with a held key.
        const lowest = (selected + 2) * list.rowHeight - list.height;
        const highest = (selected - 1) * list.rowHeight;
        const scrolled = Math.max(lowest, Math.min(list.start() - scroll.aim, highest));
        scroll.scrollTo(list.start() - scrolled, list.rowHeight);
    }
    // Add or drop apps where the list stands: the selected one keeps its place on the
    // screen, or gives it to the next that is still listed.
    function update() {
        scroll.settle();
        const before = selected;
        const scrolled = list.start() - list.contentY;
        const found = Apps.search(field.text, showingHidden);
        const places = new Map(found.map((app, place) => [Apps.idOf(app), place]));
        const next = _ids.slice(before).find(id => places.has(id));

        list.cancelFlick();
        results = found;
        if (before === 0 && scrolled < 1) selected = 0;
        else selected = next !== undefined ? places.get(next) : Math.max(0, found.length - 1);
        list.forceLayout();
        const moved = scrolled + (selected - before) * list.rowHeight;
        list.contentY = list.start() - Math.max(0, Math.min(moved, list.contentHeight - list.height));
    }
    onShowingHiddenChanged: update()
    Connections {
        target: Apps
        enabled: root.shown
        function onEntriesChanged() { root.update(); }
        function on_FindsChanged() { root.update(); }
        function onLaunchesChanged() { root.update(); }      // read from disk after the first opening
        function onHiddenChanged() { root.update(); }
    }

    function launch(app: var) {
        if (!app) return;
        if (app.confirm && armed !== Apps.idOf(app)) {
            armed = Apps.idOf(app);
            return;
        }
        if (app.kind === "tag") {
            field.input.text = "!" + app.key + " ";
            return;
        }
        if (!app.leads) Panels.close();
        Apps.launch(app);
    }

    // ── Pointer ──
    // Only a pointer that moves selects, as rows also pass beneath one that lies still.
    property var _rested: null           // where it last lay still
    function pointAt(place: int, at: point) {
        if (settling.running) return;
        if (_rested && Math.hypot(at.x - _rested.x, at.y - _rested.y) < 3) return;
        if (_rested) selected = place;
        _rested = at;
    }
    // Rows move beneath it while the card grows.
    Timer {
        id: settling
        interval: 500
    }

    // ── Opening and keys ──
    typed: field.text !== ""
    onShownChanged: {
        if (!shown) return;
        Actions.check();
        Finds.check();
        field.clear();
        showingHidden = false;
        _superHeld = false;
        _rested = null;
        settling.restart();
        search();
        // Later, as the window gives focus to its own item when it opens.
        Qt.callLater(field.takeKeyboard);
    }
    function handleKey(event: var) {
        const key = event.key;
        const ctrl = event.modifiers & Qt.ControlModifier;
        const shift = event.modifiers & Qt.ShiftModifier;
        const isUp = [Qt.Key_Up, Qt.Key_Tab].includes(key) || ctrl && [Qt.Key_K, Qt.Key_P].includes(key);
        const isDown = [Qt.Key_Down, Qt.Key_Backtab].includes(key) || ctrl && [Qt.Key_J, Qt.Key_N].includes(key);

        if (_isSuper(key)) _superHeld = true;
        if (key === Qt.Key_Escape) Panels.close();
        else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
            if (!event.isAutoRepeat) launch(results[selected]);      // holding it does not confirm
        }
        else if (isUp) moveSelection(1);
        else if (isDown) moveSelection(-1);
        else if (ctrl && shift && key === Qt.Key_H) showingHidden = !showingHidden;
        else if (ctrl && key === Qt.Key_H) { if (results.length) Apps.toggleHidden(results[selected]); }
        else return;                     // the field gets it
        event.accepted = true;
    }

    // ── Hyprland's own keybindings close it ──
    // Their keys never arrive here, but Super does, so it closes as Super comes up.
    // A change of workspace closes it at once. Super + D's own toggle can arrive after
    // Super is up, and dismissing it keeps that from opening it again.
    property bool _superHeld: false      // pressed since the launcher opened
    function _isSuper(key: int): bool {
        return [Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_Meta].includes(key);
    }
    function handleRelease(event: var) {
        if (_isSuper(event.key) && !event.isAutoRepeat && _superHeld) Panels.dismiss("launcher");
    }
    Connections {
        target: Hyprland
        enabled: root.shown
        function onRawEvent(event) {
            if (event.name === "workspace" || event.name === "activespecial") Panels.close();
        }
    }

    panelWidth: Theme.launcherWidth

    EmptyNote {
        visible: root.results.length === 0
        text: root.tag && !Finds.read(field.text).rest ? root.tag.hint : "Nothing found"
    }
    ListView {
        id: list

        readonly property int rowHeight: 44
        // Where the content stands with the first row, which is at the bottom, in view.
        function start(): real {
            return originY + contentHeight - height;
        }

        visible: count > 0
        width: parent.width
        height: Math.min(count, 8) * rowHeight
        clip: true
        verticalLayoutDirection: ListView.BottomToTop
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: root.results }
        delegate: LauncherRow {
            width: list.width
            height: list.rowHeight
            selected: index === root.selected
            armed: modelData !== null && root.armed === Apps.idOf(modelData)
            onPointed: at => root.pointAt(index, at)
            onClicked: root.launch(modelData)
        }
        SmoothScroll {
            id: scroll
            view: list
            notch: 3 * list.rowHeight
        }
    }

    TextField {
        id: field
        width: parent.width
        icon: "󰍉"
        placeholder: "Search everything, or ! for one kind"
        onTextChanged: root.search()
        onKeyPressed: event => root.handleKey(event)
        onKeyReleased: event => root.handleRelease(event)

        Txt {
            visible: root.tag !== null
            anchors.verticalCenter: parent.verticalCenter
            rightPadding: 8
            text: root.tag ? root.tag.name : ""
            color: Theme.accent
        }
        IconBtn {
            visible: Apps.hidden.length > 0 || root.showingHidden
            icon: "󰈉"
            highlight: root.showingHidden
            onClicked: root.showingHidden = !root.showingHidden
        }
    }
}
