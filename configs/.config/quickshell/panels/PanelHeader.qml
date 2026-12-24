import QtQuick
import qs.services
import qs.widgets

// The title line of a panel, or of a section in one. Anything declared inside it sits
// at the end of the line. With `backTo` it starts with a button to that panel.
Item {
    id: root

    property string title: ""
    property string backTo: ""           // the name of a panel, as in Panels
    default property alias trailing: end.data

    width: parent.width
    height: Theme.buttonSize

    IconBtn {
        id: back
        visible: root.backTo !== ""
        icon: "󰁍"
        onClicked: Panels.toggleOn(root.backTo, Panels.screen)
    }
    Txt {
        anchors.left: back.visible ? back.right : parent.left
        anchors.leftMargin: back.visible ? 6 : 0
        anchors.right: end.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        font.bold: true
    }
    Row {
        id: end
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
    }
}
