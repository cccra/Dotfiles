import QtQuick
import qs.services

// Bar items that slide out from the item after them while `open`.
Item {
    id: root

    property bool open: false
    default property alias content: strip.data

    property real shown: open ? 1 : 0    // how far they are out, 0 to 1
    Behavior on shown { NumberAnimation { duration: Theme.time(300); easing.type: Easing.OutCubic } }
    readonly property real most: BarMode.vertical ? strip.implicitHeight : strip.implicitWidth
    readonly property real out: most * shown
    // How much longer it is about to get.
    readonly property real pending: open ? most - out : 0

    visible: shown > 0
    implicitWidth: BarMode.vertical ? Theme.barSize : out
    implicitHeight: BarMode.vertical ? out : Theme.barSize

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
