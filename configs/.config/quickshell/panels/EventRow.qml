import QtQuick
import qs.services
import qs.widgets

// An event in the calendar panel, under the name of its day if it is the first one there.
// Expanded, it shows all there is to it.
Column {
    id: root

    property var event: null             // one of Calendar.events, or null for a moment as it goes
    property string heading: ""
    property bool expanded: false
    signal clicked()

    function openLink(url: string) {
        Panels.close();
        Commands.link(url);
    }

    // A detail, after its icon.
    component Detail: Row {
        id: detail
        property string icon: ""
        property string text: ""
        visible: text !== ""
        width: parent.width
        spacing: 8
        Txt {
            width: 14
            text: detail.icon
            color: Theme.dim
        }
        Linked {
            width: parent.width - 14 - parent.spacing
            source: detail.text
        }
    }
    // Text whose web addresses can be clicked. Clicks beside them reach the row.
    component Linked: Txt {
        property string source: ""
        text: Utils.withLinks(source)
        textFormat: Text.StyledText
        linkColor: Theme.accent
        wrapMode: Text.Wrap
        font.pixelSize: 11
        onLinkActivated: url => root.openLink(url)
    }

    Txt {
        visible: text !== ""
        leftPadding: 8
        topPadding: 6
        bottomPadding: 2
        text: root.heading
        font.pixelSize: Theme.fontSmall
        color: Theme.accent
    }
    Rectangle {
        width: parent.width
        height: content.implicitHeight + 12
        radius: Theme.radiusInner
        color: root.expanded || mouse.containsMouse ? Theme.surface : "transparent"

        ClickArea {
            id: mouse
            onClicked: root.clicked()
        }
        Rectangle {
            id: stripe
            x: 8
            y: 6
            width: 3
            height: content.implicitHeight
            radius: 2
            color: root.event?.color || Theme.accent
        }
        Column {
            id: content
            anchors.left: stripe.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 6
            spacing: 8

            // ── What the list has of every event ──
            Row {
                width: parent.width
                spacing: 8
                Column {
                    id: times
                    width: 44
                    Txt {
                        text: root.event?.start || "all day"
                        font.pixelSize: 11
                    }
                    Txt {
                        visible: text !== ""
                        text: root.event?.end ?? ""
                        font.pixelSize: Theme.fontSmall
                        color: Theme.dim
                    }
                }
                Column {
                    width: parent.width - times.width - parent.spacing
                    Txt {
                        width: parent.width
                        text: root.event?.title ?? ""
                        textFormat: Text.PlainText
                        wrapMode: root.expanded ? Text.Wrap : Text.NoWrap
                        font.bold: root.expanded
                        font.strikeout: root.event?.cancelled ?? false
                    }
                    Txt {
                        visible: !root.expanded && text !== ""
                        width: parent.width
                        text: [root.event?.location, root.event?.calendar].filter(part => part).join("  ·  ").replace(/\n/g, ", ")
                        textFormat: Text.PlainText
                        font.pixelSize: Theme.fontSmall
                        color: Theme.dim
                    }
                }
            }

            // ── The rest of it ──
            Loader {
                active: root.expanded && root.event !== null
                visible: active
                width: parent.width
                sourceComponent: Column {
                    id: details
                    readonly property string call: Calendar.callIn(root.event)
                    spacing: 6

                    Detail { icon: "󰅖"; text: root.event.cancelled ? "Cancelled" : "" }
                    Detail { icon: "󰥔"; text: Calendar.whenText(root.event) }
                    Detail { icon: "󰑖"; text: Calendar.repeatText(root.event.repeats) }
                    Detail { icon: "󰍎"; text: root.event.location }
                    Detail { icon: "󰀄"; text: Calendar.peopleText(root.event) }
                    Detail { icon: "󰌷"; text: root.event.url }
                    Detail { icon: "󰃭"; text: root.event.calendar }
                    // Above the description, which can be long.
                    TextBtn {
                        visible: details.call !== ""
                        small: true
                        label: "Join the call"
                        onClicked: root.openLink(details.call)
                    }
                    Linked {
                        visible: source !== ""
                        width: parent.width
                        topPadding: 2
                        source: Utils.plainNotes(root.event.notes)
                    }
                }
            }
        }
    }
}
