import QtQuick

// Icon + draggable track + percentage. `value` is 0..1; `moved` fires while dragging.
Item {
    id: s

    property real value: 0
    property string icon: ""
    property color fill: Theme.accent
    property bool muted: false
    property bool showLabel: true
    signal moved(real v)
    signal iconClicked()

    implicitHeight: 28

    IconBtn {
        id: iconBtn
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        icon: s.icon
        size: 28
        visible: s.icon !== ""
        onClicked: s.iconClicked()
    }

    Rectangle {
        id: track
        anchors.left: iconBtn.visible ? iconBtn.right : parent.left
        anchors.leftMargin: iconBtn.visible ? 8 : 0
        anchors.right: label.visible ? label.left : parent.right
        anchors.rightMargin: label.visible ? 8 : 0
        anchors.verticalCenter: parent.verticalCenter
        height: drag.pressed ? 10 : 8
        radius: height / 2
        color: Theme.surfaceHi
        Behavior on height { NumberAnimation { duration: 100 } }

        Rectangle {
            height: parent.height
            radius: parent.radius
            width: Math.max(parent.height, parent.width * Math.min(1, Math.max(0, s.value)))
            color: s.muted ? Theme.dim : s.fill
            Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: 120 } }
        }

        MouseArea {
            id: drag
            anchors.fill: parent
            anchors.margins: -8
            cursorShape: Qt.PointingHandCursor
            function update(x) { s.moved(Math.min(1, Math.max(0, (x - 8) / track.width))); }
            onPressed: e => update(e.x)
            onPositionChanged: e => { if (pressed) update(e.x); }
            onWheel: e => s.moved(Math.min(1, Math.max(0, s.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }

    Txt {
        id: label
        visible: s.showLabel
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 36
        horizontalAlignment: Text.AlignRight
        color: Theme.dim
        text: Math.round(s.value * 100) + "%"
    }
}
