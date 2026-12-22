import QtQuick

// Options side by side. The amber thumb slides to the one in use.
Rectangle {
    id: root

    property var options: []             // [{ name, label }]
    property string current: ""
    signal chosen(name: string)

    readonly property real cell: (width - 8) / Math.max(1, options.length)
    readonly property int at: options.findIndex(o => o.name === current)

    implicitHeight: 40
    radius: height / 2
    color: Theme.surface

    Rectangle {
        visible: root.at >= 0
        x: 4 + root.at * root.cell
        y: 4
        width: root.cell
        height: root.height - 8
        radius: height / 2
        color: Theme.fill
        Behavior on x { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    }
    Repeater {
        model: root.options
        Item {
            id: option
            required property var modelData
            required property int index
            readonly property bool inUse: root.at === index
            x: 4 + index * root.cell
            width: root.cell
            height: root.height

            Txt {
                anchors.centerIn: parent
                text: option.modelData.label
                font.bold: true
                color: option.inUse ? Theme.ink : mouse.containsMouse ? Theme.accent : Theme.fg
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (!option.inUse) root.chosen(option.modelData.name)
            }
        }
    }
}
