import QtQuick
import Quickshell
import Quickshell.Widgets

// Application launcher, at the bottom of the screen. The best match is the one just
// above the search field, which stays in place as the list changes length. Type to
// search; Return launches the selected one. Up and Down, Tab, or Ctrl with J/K or
// N/P move the selection.
Panel {
    id: panel
    edge: "bottom"
    panelWidth: 420

    property var results: []
    property int selected: 0
    readonly property bool typed: input.text !== ""
    property var rested: null            // where the pointer last lay still

    // The list is worked out here rather than bound, so that a launch does not
    // reorder it while the panel closes.
    function refresh() {
        results = Apps.search(input.text);
        selected = 0;
        list.positionViewAtBeginning();
    }
    function move(step: int) {
        if (!results.length) return;
        selected = (selected + step + results.length) % results.length;
        list.positionViewAtIndex(selected, ListView.Contain);
    }
    function launch(app: var) {
        if (!app) return;
        Panels.close();
        Apps.launch(app);
    }

    onShownChanged: {
        if (!shown) return;
        input.clear();
        rested = null;
        settling.restart();
        refresh();
        // The window gives focus to its own item as it opens.
        Qt.callLater(() => input.forceActiveFocus());
    }
    // Rows move beneath the pointer while the card grows.
    Timer {
        id: settling
        interval: 500
    }
    Connections {
        target: Apps
        enabled: panel.shown
        function onAllChanged() { panel.refresh(); }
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
        visible: count > 0
        width: parent.width
        height: Math.min(count, 8) * row
        clip: true
        verticalLayoutDirection: ListView.BottomToTop
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: panel.results }

        delegate: Rectangle {
            id: item
            required property var modelData
            required property int index
            readonly property bool current: index === panel.selected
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
                anchors.right: parent.right
                anchors.rightMargin: Theme.cardPad
                anchors.verticalCenter: parent.verticalCenter
                Txt {
                    width: parent.width
                    text: item.modelData ? item.modelData.name : ""
                    textFormat: Text.PlainText
                    font.bold: item.current
                    color: item.current ? Theme.accent : Theme.fg
                }
                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: item.modelData ? item.modelData.genericName || item.modelData.comment : ""
                    textFormat: Text.PlainText
                    font.pixelSize: Theme.small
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
            anchors.right: parent.right
            anchors.rightMargin: Theme.cardPad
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
                if (e.key === Qt.Key_Escape) Panels.close();
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) panel.launch(panel.results[panel.selected]);
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Tab || ctrl && (e.key === Qt.Key_K || e.key === Qt.Key_P)) panel.move(1);
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_Backtab || ctrl && (e.key === Qt.Key_J || e.key === Qt.Key_N)) panel.move(-1);
                else return;
                e.accepted = true;
            }

            Txt {
                visible: input.text === ""
                text: "Search apps"
                color: Theme.dim
                font.pixelSize: 13
            }
        }
    }
}
