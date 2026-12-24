import QtQuick
import qs.services
import qs.widgets

// The title line of a panel or of a section in one. Anything declared inside it
// sits at the end of the line.
Item {
    id: header

    property string title: ""
    default property alias trailing: end.data

    width: parent.width
    height: Theme.buttonSize

    Txt {
        anchors.left: parent.left
        anchors.right: end.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: header.title
        font.bold: true
    }
    Row {
        id: end
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
    }
}
