import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.services
import qs.widgets

// Application launcher, at the bottom of the screen. The best match is the one just
// above the search field, which stays in place as the list changes length. Type to
// search; Return launches the selected one. Up and Down, Tab, or Ctrl with J/K or
// N/P move the selection. The eye on the selected app, or Ctrl+H, hides it; the eye in
// the search field, or Ctrl+Shift+H, includes the hidden ones, where the same shows it again.
Panel {
    id: panel
    edge: "bottom"
    panelWidth: Theme.launcherWidth

    property var results: []
    property var ids: []                 // of the results, which outlast the entries
    onResultsChanged: ids = results.map(app => app.id)
    property int selected: 0
    readonly property bool typed: input.text !== ""
    property bool showingHidden: false   // including the hidden apps
    property var rested: null            // where the pointer last lay still

    // The list is worked out here rather than bound, so that a launch does not
    // reorder it while the panel closes.
    function refresh() {
        results = Apps.search(input.text, showingHidden);
        selected = 0;
        glide.stop();
        list.positionViewAtBeginning();
    }
    function move(step: int) {
        if (!results.length) return;
        selected = (selected + step + results.length) % results.length;
        // The row beyond it stays in view too. From more than a row away the list jumps
        // closer, to keep up with a held key.
        const scrolled = list.start() - glide.aim;
        glide.scrollTo(list.start() - Math.max((selected + 2) * list.row - list.height, Math.min(scrolled, (selected - 1) * list.row)), list.row);
    }
    // Drop or add apps where the list stands: the selected one keeps its place on the
    // screen, or gives it to the next that is listed.
    function update() {
        glide.settle();
        const at = selected, scrolled = list.start() - list.contentY;
        const now = Apps.search(input.text, showingHidden);
        const places = new Map(now.map((app, i) => [app.id, i]));
        const next = ids.slice(at).find(id => places.has(id));
        const to = at === 0 && scrolled < 1 ? 0 : next !== undefined ? places.get(next) : Math.max(0, now.length - 1);
        list.cancelFlick();
        results = now;
        selected = to;
        list.forceLayout();
        list.contentY = list.start() - Math.max(0, Math.min(scrolled + (to - at) * list.row, list.contentHeight - list.height));
    }
    function launch(app: var) {
        if (!app) return;
        Panels.close();
        Apps.launch(app);
    }

    onShownChanged: {
        if (!shown) return;
        input.clear();
        showingHidden = false;
        superHeld = false;
        rested = null;
        settling.restart();
        refresh();
        // The window gives focus to its own item as it opens.
        Qt.callLater(() => input.forceActiveFocus());
    }
    onShowingHiddenChanged: update()
    // Rows move beneath the pointer while the card grows.
    Timer {
        id: settling
        interval: 500
    }
    Connections {
        target: Apps
        enabled: panel.shown
        function onEntriesChanged() { panel.update(); }
        function onLaunchesChanged() { panel.update(); }     // read from disk after the first opening
        function onHiddenChanged() { panel.update(); }
    }

    // ── Hyprland's own keybindings close it ──
    // Their keys never arrive here, but Super does, so it closes as Super comes up.
    // A change of workspace closes it at once. Super + D's own toggle can arrive after
    // Super is up, and dismissing it keeps that from opening it again.
    property bool superHeld: false       // pressed since the launcher opened
    function isSuper(key: int): bool {
        return key === Qt.Key_Super_L || key === Qt.Key_Super_R || key === Qt.Key_Meta;
    }
    Connections {
        target: Hyprland
        enabled: panel.shown
        function onRawEvent(event) {
            if (event.name === "workspace" || event.name === "activespecial") Panels.close();
        }
    }

    Txt {
        visible: panel.results.length === 0
        width: parent.width
        height: 60
        horizontalAlignment: Text.AlignHCenter
        text: "No apps found"
        color: Theme.dim
    }

    // ── Results ──
    ListView {
        id: list
        readonly property int row: 44
        // Where the content stands with the first row, at the bottom, in view.
        function start(): real { return originY + contentHeight - height; }
        visible: count > 0
        width: parent.width
        height: Math.min(count, 8) * row
        clip: true
        verticalLayoutDirection: ListView.BottomToTop
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: panel.results }
        SmoothScroll {
            id: glide
            view: list
            notch: 3 * list.row
        }

        delegate: Rectangle {
            id: item
            required property var modelData
            required property int index
            readonly property bool current: index === panel.selected
            readonly property bool off: modelData !== null && Apps.hidden.includes(modelData.id)
            readonly property string icon: modelData ? Apps.icon(modelData) : ""

            width: ListView.view.width
            height: list.row
            radius: Theme.radiusInner
            color: current ? Theme.surfaceHi : "transparent"

            IconImage {
                id: art
                x: Theme.cardPad
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 24
                visible: item.icon !== ""
                opacity: item.off ? 0.4 : 1
                source: item.icon
                asynchronous: true
            }
            Txt {
                visible: !art.visible
                anchors.centerIn: art
                text: "󰣆"
                font.pixelSize: 20
                color: Theme.dim
            }
            Column {
                anchors.left: art.right
                anchors.leftMargin: 12
                anchors.right: item.current ? eye.left : parent.right
                anchors.rightMargin: item.current ? 6 : Theme.cardPad
                anchors.verticalCenter: parent.verticalCenter
                Txt {
                    width: parent.width
                    text: item.modelData ? item.modelData.name : ""
                    textFormat: Text.PlainText
                    font.bold: item.current
                    font.strikeout: item.off
                    color: item.current ? Theme.accent : item.off ? Theme.dim : Theme.fg
                }
                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: item.modelData ? item.modelData.genericName || item.modelData.comment : ""
                    textFormat: Text.PlainText
                    font.pixelSize: Theme.fontSmall
                    color: Theme.dim
                }
            }
            Ripple { id: ripple }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                // Only a pointer that moves selects: rows also pass beneath a still one.
                onPositionChanged: e => {
                    if (settling.running) return;
                    const at = mapToItem(null, e.x, e.y), from = panel.rested;
                    if (from && Math.hypot(at.x - from.x, at.y - from.y) < 3) return;
                    panel.rested = at;
                    if (from) panel.selected = item.index;
                }
                onPressed: e => ripple.press(e.x, e.y)
                onClicked: panel.launch(item.modelData)
            }
            IconBtn {
                id: eye
                visible: item.current
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                icon: item.off ? "󰈈" : "󰈉"
                onClicked: Apps.toggleHidden(item.modelData)
            }
        }
    }

    // ── Search ──
    Rectangle {
        width: parent.width
        height: 36
        radius: Theme.radiusInner
        color: Theme.surface

        Txt {
            id: glass
            x: Theme.cardPad
            anchors.verticalCenter: parent.verticalCenter
            text: "󰍉"
            font.pixelSize: 16
            color: Theme.accent
        }
        TextInput {
            id: input
            anchors.left: glass.right
            anchors.leftMargin: 10
            anchors.right: hiddenBtn.visible ? hiddenBtn.left : parent.right
            anchors.rightMargin: hiddenBtn.visible ? 6 : Theme.cardPad
            anchors.verticalCenter: parent.verticalCenter
            clip: true
            color: Theme.fg
            selectionColor: Theme.fill
            selectedTextColor: Theme.ink
            font.family: Theme.font
            font.pixelSize: 13
            onTextChanged: panel.refresh()

            Keys.onPressed: e => {
                const ctrl = e.modifiers & Qt.ControlModifier;
                if (panel.isSuper(e.key)) panel.superHeld = true;
                if (e.key === Qt.Key_Escape) Panels.close();
                else if (ctrl && e.key === Qt.Key_H) {
                    if (e.modifiers & Qt.ShiftModifier) panel.showingHidden = !panel.showingHidden;
                    else if (panel.results.length) Apps.toggleHidden(panel.results[panel.selected]);
                }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) panel.launch(panel.results[panel.selected]);
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Tab || ctrl && (e.key === Qt.Key_K || e.key === Qt.Key_P)) panel.move(1);
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_Backtab || ctrl && (e.key === Qt.Key_J || e.key === Qt.Key_N)) panel.move(-1);
                else return;
                e.accepted = true;
            }
            Keys.onReleased: e => {
                if (panel.isSuper(e.key) && !e.isAutoRepeat && panel.superHeld) Panels.dismiss("launcher");
            }

            Txt {
                visible: input.text === ""
                text: "Search apps"
                color: Theme.dim
                font.pixelSize: 13
            }
        }
        IconBtn {
            id: hiddenBtn
            visible: Apps.hidden.length > 0 || panel.showingHidden
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            icon: "󰈉"
            highlight: panel.showingHidden
            onClicked: panel.showingHidden = !panel.showingHidden
        }
    }
}
