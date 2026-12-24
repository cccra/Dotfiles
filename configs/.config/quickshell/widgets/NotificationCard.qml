import QtQuick
import qs.services

// One notification, in the history panel or as a toast. Text is shown plain:
// any program can send one.
Rectangle {
    id: card

    required property var entry
    property bool toast: false
    readonly property bool hovered: hover.hovered
    signal clicked()
    signal closed()

    implicitHeight: Math.max(col.implicitHeight, pic.visible ? pic.height : 0) + 2 * Theme.cardPad
    radius: Theme.radiusInner
    color: hovered ? Theme.surfaceHi : Theme.surface
    Behavior on color { ColorAnimation { duration: 120 } }

    function age(ms) {
        Notifs.now;                      // re-evaluated as time passes
        const m = Math.floor((Date.now() - ms) / 60000);
        if (m < 1) return "now";
        if (m < 60) return m + "m";
        return m < 1440 ? Math.floor(m / 60) + "h" : Math.floor(m / 1440) + "d";
    }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        enabled: card.toast || card.entry.clickable
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? card.closed() : card.clicked()
    }

    Rectangle {
        visible: card.entry.critical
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
        id: pic
        visible: source.toString() !== "" && status !== Image.Error
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.cardPad
        width: 32
        height: 32
        source: card.entry.icon
        sourceSize.width: 64
        sourceSize.height: 64
        fillMode: Image.PreserveAspectFit
        asynchronous: true
    }

    Column {
        id: col
        anchors.left: pic.visible ? pic.right : parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.cardPad
        spacing: 2

        Item {
            width: parent.width
            height: 14
            Txt {
                anchors.left: parent.left
                anchors.right: when.left
                anchors.rightMargin: 8
                text: card.entry.app
                textFormat: Text.PlainText
                font.pixelSize: 10
                color: Theme.dim
            }
            Txt {
                id: when
                anchors.right: parent.right
                visible: !hover.hovered
                text: card.age(card.entry.time)
                font.pixelSize: 10
                color: Theme.dim
            }
        }
        Txt {
            width: parent.width
            text: card.entry.summary
            textFormat: Text.PlainText
            font.bold: true
            color: card.entry.critical ? Theme.red : Theme.fg
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: card.entry.body
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: card.toast ? 5 : 3
            font.pixelSize: 11
        }

        Flow {
            visible: card.entry.actions.length > 0
            width: parent.width
            topPadding: 6
            spacing: 6
            Repeater {
                model: card.entry.actions
                Rectangle {
                    id: button
                    required property var modelData
                    width: Math.min(label.implicitWidth + 20, parent.width)
                    height: 22
                    radius: 11
                    color: mouse.containsMouse ? Theme.fill : Theme.accentSoft
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Txt {
                        id: label
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, parent.width - 16)
                        text: button.modelData.text
                        textFormat: Text.PlainText
                        font.pixelSize: 10
                        color: mouse.containsMouse ? Theme.ink : Theme.fg
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: button.modelData.run()
                    }
                }
            }
        }
    }

    IconBtn {
        visible: card.hovered
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 4
        icon: "󰅖"
        size: 22
        onClicked: card.closed()
    }
}
