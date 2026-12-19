import QtQuick

// Quick-settings tile: left click toggles, right click opens the detailed tool.
Rectangle {
    id: tile

    property string icon: ""
    property string label: ""
    property string sub: ""
    property bool on: false
    signal clicked()
    signal rightClicked()

    implicitHeight: 48
    radius: 8
    color: on ? Theme.accent : (mouse.containsMouse ? Theme.surfaceHi : Theme.surface)
    Behavior on color { ColorAnimation { duration: 150 } }

    Txt {
        id: glyph
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: tile.icon
        font.pixelSize: 18
        color: tile.on ? Theme.ink : Theme.fg
    }

    Column {
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        Txt {
            width: parent.width
            text: tile.label
            font.bold: true
            color: tile.on ? Theme.ink : Theme.fg
        }
        Txt {
            width: parent.width
            visible: text !== ""
            text: tile.sub
            font.pixelSize: 10
            color: tile.on ? Theme.ink : Theme.dim
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? tile.rightClicked() : tile.clicked()
    }
}
