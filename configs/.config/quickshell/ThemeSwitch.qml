import QtQuick

// Light and dark, side by side. The amber thumb slides to the one in use.
Rectangle {
    id: root

    implicitHeight: 40
    radius: height / 2
    color: Theme.surface

    Rectangle {
        x: Theme.name === "light" ? 4 : root.width / 2
        y: 4
        width: root.width / 2 - 4
        height: root.height - 8
        radius: height / 2
        color: Theme.fill
        Behavior on x { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    }
    Repeater {
        model: [{ name: "light", label: "󰖙  Light" }, { name: "dark", label: "󰖔  Dark" }]
        Item {
            id: half
            required property var modelData
            required property int index
            readonly property bool current: Theme.name === modelData.name
            x: index * root.width / 2
            width: root.width / 2
            height: root.height

            Txt {
                anchors.centerIn: parent
                text: half.modelData.label
                font.bold: true
                color: half.current ? Theme.ink : mouse.containsMouse ? Theme.accent : Theme.fg
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (!half.current) Theme.set(half.modelData.name)
            }
        }
    }
}
