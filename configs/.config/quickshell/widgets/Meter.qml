import QtQuick
import qs.services

// Labelled read-only bar: "label ........ detail" over a thin fill.
Column {
    id: m

    property string label: ""
    property string detail: ""
    property real value: 0
    property color fill: value > 0.9 ? Theme.red : Theme.accent

    spacing: 4

    Item {
        width: parent.width
        height: 14
        Txt { anchors.left: parent.left; text: m.label }
        Txt { anchors.right: parent.right; text: m.detail; color: Theme.dim }
    }

    Rectangle {
        width: parent.width
        height: Theme.track
        radius: height / 2
        color: Theme.surfaceHi
        Rectangle {
            height: parent.height
            radius: parent.radius
            width: parent.width * Math.min(1, Math.max(0, m.value))
            color: m.fill
            Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        }
    }
}
