import QtQuick
import qs.services

// Bar items that slide out from the item after them while `open`.
Item {
    id: root

    property bool open: false
    default property alias content: strip.data

    property real shown: open ? 1 : 0    // how far they are out, 0 to 1
    Behavior on shown { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    // How much longer it is about to get.
    readonly property real pending: !open ? 0
        : (BarMode.vertical ? strip.implicitHeight : strip.implicitWidth) * (1 - shown)

    visible: shown > 0
    implicitWidth: BarMode.vertical ? Theme.barSize : strip.implicitWidth * shown
    implicitHeight: BarMode.vertical ? strip.implicitHeight * shown : Theme.barSize

    // Cut off along the bar only: the items reach the screen edge.
    Item {
        anchors.fill: parent
        anchors.topMargin: BarMode.vertical ? 0 : -Theme.barGap
        anchors.leftMargin: BarMode.vertical ? -Theme.barGap : 0
        clip: true
        BarStrip {
            id: strip
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }
}
