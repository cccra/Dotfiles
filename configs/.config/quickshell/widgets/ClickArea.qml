import QtQuick

// Makes what it is placed in clickable: a hand for a pointer, and `containsMouse` to
// light it up.
MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
}
