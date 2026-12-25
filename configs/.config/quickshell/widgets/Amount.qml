import QtQuick
import qs.services

// A setting on a line: its name, and a slider for how much. The slider goes in steps.
Item {
    id: root

    property string title: ""
    property real value: 0
    property real from: 0
    property real to: 1
    property real step: 1
    property string reading: value               // beside the slider
    property bool usable: true                   // faded while it is not
    signal moved(value: real)
    readonly property alias held: slider.held

    implicitHeight: 22
    enabled: usable
    opacity: usable ? 1 : 0.35

    Txt {
        height: parent.height
        text: root.title
        color: Theme.dim
    }
    Slider {
        id: slider
        x: 84
        width: parent.width - x
        anchors.verticalCenter: parent.verticalCenter
        thickness: 12
        stepped: true
        wheel: false                             // it is in a panel that scrolls
        value: (root.value - root.from) / (root.to - root.from)
        reading: root.reading
        onMoved: part => {
            const steps = Math.round(part * (root.to - root.from) / root.step);
            root.moved(Number((root.from + steps * root.step).toFixed(2)));
        }
    }
}
