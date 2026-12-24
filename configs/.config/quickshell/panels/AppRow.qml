import QtQuick
import Quickshell.Widgets
import qs.services
import qs.widgets

// An app in the launcher. The selected one has a button that hides it, or shows it again.
Rectangle {
    id: root

    required property var modelData      // the app, or null once it is uninstalled
    required property int index
    property bool selected: false
    signal pointed(at: point)            // the pointer moved here, in the window
    signal clicked()

    readonly property bool hidden: modelData !== null && Apps.hidden.includes(modelData.id)
    readonly property string icon: modelData ? Apps.icon(modelData) : ""

    radius: Theme.radiusInner
    color: selected ? Theme.surfaceHi : "transparent"

    IconImage {
        id: picture
        x: Theme.cardPad
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 24
        visible: root.icon !== ""
        opacity: root.hidden ? 0.4 : 1
        source: root.icon
        asynchronous: true
    }
    Txt {
        visible: !picture.visible
        anchors.centerIn: picture
        text: "󰣆"
        font.pixelSize: 20
        color: Theme.dim
    }
    Column {
        anchors.left: picture.right
        anchors.leftMargin: 12
        anchors.right: root.selected ? eye.left : parent.right
        anchors.rightMargin: root.selected ? 6 : Theme.cardPad
        anchors.verticalCenter: parent.verticalCenter
        Txt {
            width: parent.width
            text: root.modelData ? root.modelData.name : ""
            textFormat: Text.PlainText
            font.bold: root.selected
            font.strikeout: root.hidden
            color: root.selected ? Theme.accent : root.hidden ? Theme.dim : Theme.fg
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: root.modelData ? root.modelData.genericName || root.modelData.comment : ""
            textFormat: Text.PlainText
            font.pixelSize: Theme.fontSmall
            color: Theme.dim
        }
    }
    Ripple { id: ripple }
    ClickArea {
        onPositionChanged: event => root.pointed(mapToItem(null, event.x, event.y))
        onPressed: event => ripple.press(event.x, event.y)
        onClicked: root.clicked()
    }
    IconBtn {
        id: eye
        visible: root.selected
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        icon: root.hidden ? "󰈈" : "󰈉"
        onClicked: Apps.toggleHidden(root.modelData)
    }
}
