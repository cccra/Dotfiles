import QtQuick
import qs.services

// Options side by side, of which one is in use. The amber thumb slides to it.
Rectangle {
    id: root

    property var options: []             // [{ name, label }]
    property string current: ""          // the name of the one in use
    property bool fitted: false          // as wide as their labels need, instead of all the same
    signal chosen(name: string)

    readonly property int margin: 4      // around the thumb
    readonly property int currentIndex: options.findIndex(option => option.name === current)

    // Where each option goes: [{ x, width }].
    readonly property var cells: {
        const labels = options.map(option => fitted ? metrics.advanceWidth(option.label) : 0);
        const taken = labels.reduce((sum, width) => sum + width, 0);
        const spare = (width - 2 * margin - taken) / Math.max(1, options.length);
        let x = margin;
        return labels.map(label => {
            const cell = { x: x, width: label + spare };
            x += cell.width;
            return cell;
        });
    }
    FontMetrics {
        id: metrics
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
    }

    implicitHeight: 40
    radius: height / 2
    color: Theme.surface

    Rectangle {
        id: thumb
        visible: root.currentIndex >= 0
        x: root.cells[root.currentIndex]?.x ?? root.margin
        y: root.margin
        width: root.cells[root.currentIndex]?.width ?? 0
        height: root.height - 2 * root.margin
        radius: height / 2
        color: Theme.fill
        Behavior on x { Spring { duration: Theme.time(500) } }
        Behavior on width { NumberAnimation { duration: Theme.time(200) } }
    }
    Repeater {
        model: root.options
        Item {
            id: option
            required property var modelData
            required property int index
            readonly property bool inUse: root.currentIndex === index

            x: root.cells[index]?.x ?? 0
            width: root.cells[index]?.width ?? 0
            height: root.height

            Txt {
                anchors.centerIn: parent
                text: option.modelData.label
                font.bold: true
                color: option.inUse ? Theme.ink : mouse.containsMouse ? Theme.accent : Theme.fg
            }
            ClickArea {
                id: mouse
                onClicked: if (!option.inUse) root.chosen(option.modelData.name)
            }
        }
    }
}
