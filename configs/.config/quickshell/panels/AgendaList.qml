import QtQuick
import qs.services
import qs.widgets

// The events of one day, or of the coming two weeks under the name of each day.
Flickable {
    id: root

    property date now
    property string day: ""              // as "2026-12-24", or "" for what is coming up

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

    contentHeight: column.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: column
        width: root.width
        spacing: Theme.spacing

        Txt {
            visible: root.lines.length === 0
            width: parent.width
            color: Theme.dim
            text: !Calendar.loaded ? "Loading…" : root.day ? "No events" : "Nothing in the next two weeks"
        }
        Repeater {
            model: root.lines
            Column {
                id: line
                required property var modelData
                readonly property var event: modelData.event
                width: parent.width
                spacing: 4

                Txt {
                    visible: text !== ""
                    topPadding: 2
                    text: line.modelData.heading
                    font.pixelSize: Theme.fontSmall
                    color: Theme.accent
                }
                Item {
                    width: parent.width
                    height: Math.max(times.implicitHeight, about.implicitHeight)
                    Rectangle {
                        id: stripe
                        width: 3
                        height: parent.height
                        radius: 2
                        color: line.event.color || Theme.accent
                    }
                    Column {
                        id: times
                        anchors.left: stripe.right
                        anchors.leftMargin: 8
                        width: 44
                        Txt {
                            text: line.event.start || "all day"
                            font.pixelSize: 11
                        }
                        Txt {
                            visible: text !== ""
                            text: line.event.end
                            font.pixelSize: Theme.fontSmall
                            color: Theme.dim
                        }
                    }
                    Column {
                        id: about
                        anchors.left: times.right
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        Txt {
                            width: parent.width
                            text: line.event.title
                        }
                        Txt {
                            visible: text !== ""
                            width: parent.width
                            text: [line.event.location, line.event.calendar].filter(part => part).join("  ·  ")
                            font.pixelSize: Theme.fontSmall
                            color: Theme.dim
                        }
                    }
                }
            }
        }
    }
}
