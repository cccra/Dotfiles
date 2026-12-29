import QtQuick
import Quickshell
import qs.services
import qs.widgets

// The events of one day, or of the coming two weeks under the name of each day. A click on
// one shows all of it, and another click closes it again.
Flickable {
    id: root

    property date now
    property string day: ""              // as "2026-12-24", or "" for what is coming up
    property string expanded: ""         // the key of the event that is shown whole

    readonly property int daysAhead: 14
    readonly property int most: 12       // events listed of what is coming up

    // [{ heading, event }], where the first event of a day has its heading.
    readonly property var lines: {
        if (day) return (Calendar.events[day] || []).map(event => ({ heading: "", event: event }));

        const lines = [];
        const time = Qt.formatTime(now, "HH:mm");
        for (let ahead = 0; ahead < daysAhead; ahead++) {
            const date = new Date(now.getFullYear(), now.getMonth(), now.getDate() + ahead);
            let heading = ahead === 0 ? "Today" : ahead === 1 ? "Tomorrow" : Qt.formatDate(date, "ddd d MMM");
            for (const event of Calendar.events[Qt.formatDate(date, "yyyy-MM-dd")] || []) {
                if (ahead === 0 && event.end && event.end < time) continue;          // it is over
                if (lines.length === most) return lines;
                lines.push({ heading: heading, event: event });
                heading = "";
            }
        }
        return lines;
    }
    // By the key of the event, so that a row stays as it is while the events are read again.
    readonly property var _byKey: Object.assign({}, ...lines.map(line => ({ [line.event.key]: line })))
    readonly property var _keys: Object.keys(_byKey)

    // From the first line, with nothing expanded.
    function startOver() {
        expanded = "";
        scroll.stop();
        contentY = 0;
    }
    onDayChanged: startOver()

    // ── All of the expanded event in view, or as much as fits from its first line ──
    // It can still have to be read, and takes a moment to get its height.
    property bool _toReveal: false
    onExpandedChanged: {
        _toReveal = expanded !== "";
        revealing.restart();
    }
    on_KeysChanged: revealing.restart()
    Timer {
        id: revealing
        interval: 50
        onTriggered: {
            const row = rows.itemAt(root._keys.indexOf(root.expanded));
            if (!root._toReveal || !row) return;
            root._toReveal = false;
            const end = row.y + row.height - root.height;
            if (row.y < root.contentY || end > root.contentY) scroll.scrollTo(Math.min(row.y, Math.max(end, 0)), Infinity);
        }
    }

    contentHeight: column.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    SmoothScroll {
        id: scroll
        view: root
    }

    Column {
        id: column
        width: root.width
        spacing: 2

        Txt {
            visible: root.lines.length === 0
            width: parent.width
            color: Theme.dim
            text: !Calendar.loaded ? "Loading…" : root.day ? "No events" : "Nothing in the next two weeks"
        }
        Repeater {
            id: rows
            model: ScriptModel { values: root._keys }
            EventRow {
                required property string modelData
                readonly property var line: root._byKey[modelData]
                width: column.width
                heading: line?.heading ?? ""
                event: line?.event ?? null
                expanded: root.expanded === modelData
                onClicked: root.expanded = expanded ? "" : modelData
            }
        }
    }
}
