import QtQuick

// Bar items that slide out from the item after them while `open`.
Item {
    id: root

    property bool open: false
    default property alias content: strip.data
    property real shown: open ? 1 : 0
    // How much longer it is about to get.
    readonly property real pending: open ? (Mode.vertical ? strip.implicitHeight : strip.implicitWidth) * (1 - shown) : 0
    Behavior on shown { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

    visible: shown > 0
    implicitWidth: Mode.vertical ? Theme.barSize : strip.implicitWidth * shown
    implicitHeight: Mode.vertical ? strip.implicitHeight * shown : Theme.barSize

    // Cut off along the bar only: the items reach the screen edge.
    Item {
        anchors.fill: parent
        anchors.topMargin: Mode.vertical ? 0 : -Theme.barGap
        anchors.leftMargin: Mode.vertical ? -Theme.barGap : 0
        clip: true
        Strip {
            id: strip
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }
}
