import QtQuick
import qs.services

// One notification, in the history panel or as a toast. Text is shown plain:
// any program can send one. It goes in a CardList.
Rectangle {
    id: root

    required property var entry          // a NotificationEntry
    property bool toast: false
    property int lines: 1000             // of text at the most, title and all
    readonly property bool hovered: hover.hovered
    signal clicked()
    signal closed()                      // by the cross, or a right click

    // The entry stays for as long as a card shows it.
    Component.onCompleted: entry.cards++
    Component.onDestruction: if (entry) entry.cards--

    // How long ago it came, such as "5m".
    readonly property string age: {
        Notifs.now;                      // looked at only to work this out again as time passes
        const minutes = Math.floor((Date.now() - entry.time) / 60000);
        if (minutes < 1) return "now";
        if (minutes < 60) return minutes + "m";
        if (minutes < 1440) return Math.floor(minutes / 60) + "h";
        return Math.floor(minutes / 1440) + "d";
    }

    implicitHeight: Math.max(column.implicitHeight, picture.visible ? picture.height : 0) + 2 * Theme.cardPad
    onHeightChanged: ListView.view?.fit()
    radius: Theme.radiusInner
    color: hovered ? Theme.surfaceHi : Theme.surface
    Behavior on color { ColorAnimation { duration: Theme.time(120) } }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        enabled: root.toast || root.entry.clickable
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? root.closed() : root.clicked()
    }

    // A red line beside a critical one.
    Rectangle {
        visible: root.entry.critical
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        width: 3
        radius: 2
        color: Theme.red
    }

    Image {
        id: picture
        visible: source.toString() !== "" && status !== Image.Error
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.cardPad
        width: 32
        height: 32
        source: root.entry.icon
        sourceSize.width: 64
        sourceSize.height: 64
        fillMode: Image.PreserveAspectFit
        asynchronous: true
    }

    Column {
        id: column
        anchors.left: picture.visible ? picture.right : parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.cardPad
        spacing: 2

        // ── Program and age ──
        Item {
            width: parent.width
            height: 14
            Txt {
                anchors.left: parent.left
                anchors.right: ageText.left
                anchors.rightMargin: 8
                text: root.entry.app
                textFormat: Text.PlainText
                font.pixelSize: Theme.fontSmall
                color: Theme.dim
            }
            Txt {
                id: ageText
                anchors.right: parent.right
                visible: !root.hovered           // the cross takes its place
                text: root.age
                font.pixelSize: Theme.fontSmall
                color: Theme.dim
            }
        }

        // ── Text ──
        // The column takes a new height in at once, so that the list has it before it moves cards.
        Txt {
            id: title
            width: parent.width
            text: root.entry.summary
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: Math.max(1, Math.floor(root.lines / 3))
            onHeightChanged: column.forceLayout()
            font.bold: true
            color: root.entry.critical ? Theme.red : Theme.fg
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: root.entry.body
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: Math.max(1, root.lines - title.lineCount)
            font.pixelSize: 11
            onHeightChanged: column.forceLayout()
        }

        // ── Buttons, for what the program offers to do ──
        Flow {
            visible: root.entry.actions.length > 0
            width: parent.width
            topPadding: 6
            spacing: 6
            Repeater {
                model: root.entry.actions
                Rectangle {
                    id: button
                    required property var modelData
                    width: Math.min(label.implicitWidth + 20, parent.width)
                    height: 22
                    radius: 11
                    color: mouse.containsMouse ? Theme.fill : Theme.accentSoft
                    Behavior on color { ColorAnimation { duration: Theme.time(120) } }

                    Txt {
                        id: label
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, parent.width - 16)
                        text: button.modelData.text
                        textFormat: Text.PlainText
                        font.pixelSize: Theme.fontSmall
                        color: mouse.containsMouse ? Theme.ink : Theme.fg
                    }
                    ClickArea {
                        id: mouse
                        onClicked: button.modelData.run()
                    }
                }
            }
        }
    }

    IconBtn {
        visible: root.hovered
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 4
        icon: "󰅖"
        size: 22
        onClicked: root.closed()
    }
}
