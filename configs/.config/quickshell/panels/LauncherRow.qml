import QtQuick
import Quickshell.Widgets
import qs.services
import qs.widgets

// An app, action or page in the launcher. The selected one has a button that hides it, or shows it again.
Rectangle {
    id: root

    required property var modelData      // what it is, or null once it is uninstalled
    required property int index
    property bool selected: false
    property bool armed: false           // waits for a second press
    signal pointed(at: point)            // the pointer moved here, in the window
    signal clicked()

    readonly property bool hidden: modelData !== null && Apps.hidden.includes(Apps.idOf(modelData))
    readonly property string icon: modelData ? Apps.icon(modelData) : ""
    // An action or a page, which have the same kind of icon and details.
    readonly property var action: Apps.isAction(modelData) || Specs.isPage(modelData) ? modelData : null
    readonly property string detail: {
        if (armed) return "Again to confirm";
        if (action) return action.detail;
        return modelData ? modelData.genericName || modelData.comment : "";
    }

    radius: Theme.radiusInner
    color: armed ? Theme.red : selected ? Theme.surfaceHi : "transparent"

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
        text: root.action ? root.action.icon : "󰣆"
        font.pixelSize: 20
        opacity: root.hidden ? 0.4 : 1
        color: root.armed ? Theme.overRed : !root.action ? Theme.dim : root.action.on === true ? Theme.accent : Theme.fg
    }
    Column {
        anchors.left: picture.right
        anchors.leftMargin: 12
        anchors.right: eye.visible ? eye.left : parent.right
        anchors.rightMargin: eye.visible ? 6 : Theme.cardPad
        anchors.verticalCenter: parent.verticalCenter
        Txt {
            width: parent.width
            text: root.modelData ? root.modelData.name : ""
            textFormat: Text.PlainText
            font.bold: root.selected
            font.strikeout: root.hidden
            color: root.armed ? Theme.overRed : root.selected ? Theme.accent : root.hidden ? Theme.dim : Theme.fg
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: root.detail
            textFormat: Text.PlainText
            font.pixelSize: Theme.fontSmall
            color: root.armed ? Theme.overRed : Theme.dim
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
        visible: root.selected && !root.armed && Apps.canHide(root.modelData)
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        icon: root.hidden ? "󰈈" : "󰈉"
        onClicked: Apps.toggleHidden(root.modelData)
    }
}
