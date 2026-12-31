import QtQuick
import qs.services

// How full something is: a label and a detail over a bar, which turns red when it is
// nearly full.
Column {
    id: root

    property string label: ""
    property string detail: ""
    property real value: 0               // 0 to 1

    spacing: 4

    Item {
        width: parent.width
        height: 14
        Txt {
            anchors.left: parent.left
            text: root.label
        }
        Txt {
            anchors.right: parent.right
            text: root.detail
            color: Theme.dim
        }
    }
    Rectangle {
        width: parent.width
        height: Theme.track
        radius: height / 2
        color: Theme.accentTrack
        Rectangle {
            width: parent.width * Utils.clamp(root.value, 0, 1)
            height: parent.height
            radius: parent.radius
            color: root.value > 0.9 ? Theme.red : Theme.fill
            Behavior on width { enabled: root.visible; NumberAnimation { duration: Theme.time(300); easing.type: Easing.OutCubic } }
        }
    }
}
