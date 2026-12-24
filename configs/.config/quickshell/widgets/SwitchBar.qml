import QtQuick
import qs.services

// Options side by side. The amber thumb slides to the one in use.
Rectangle {
    id: root

    property var options: []             // [{ name, label }]
    property string current: ""
    property bool fitted: false          // as wide as their labels need, instead of all the same
    signal chosen(name: string)

    readonly property int at: options.findIndex(o => o.name === current)
    readonly property var cells: {       // [{ x, width }]
        const labels = options.map(o => fitted ? metrics.advanceWidth(o.label) : 0);
        const spare = (width - 8 - labels.reduce((sum, w) => sum + w, 0)) / Math.max(1, options.length);
        let x = 4;
        return labels.map(w => {
            const cell = { x: x, width: w + spare };
            x += cell.width;
            return cell;
        });
    }
    FontMetrics {
        id: metrics
        font.family: Theme.font
        font.pixelSize: 12
        font.bold: true
    }

    implicitHeight: 40
    radius: height / 2
    color: Theme.surface

    Rectangle {
        visible: root.at >= 0
        x: root.at >= 0 ? root.cells[root.at].x : 4
        y: 4
        width: root.at >= 0 ? root.cells[root.at].width : 0
        height: root.height - 8
        radius: height / 2
        color: Theme.fill
        Behavior on x { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
        Behavior on width { NumberAnimation { duration: 200 } }
    }
    Repeater {
        model: root.options
        Item {
            id: option
            required property var modelData
            required property int index
            readonly property bool inUse: root.at === index
            x: root.cells[index]?.x ?? 0
            width: root.cells[index]?.width ?? 0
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
