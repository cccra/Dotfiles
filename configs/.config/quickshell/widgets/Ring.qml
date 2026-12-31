import QtQuick
import QtQuick.Shapes
import qs.services

// A round gauge: an open ring with a reading and a detail in the middle, and its
// name in the opening at the bottom.
Item {
    id: root

    property real value: 0               // 0 to 1
    property string text: ""
    property string detail: ""
    property string name: ""
    property color fill: value > 0.9 ? Theme.red : Theme.fill
    property real thickness: 7

    readonly property real sweep: 270    // degrees, of the whole ring

    // The filled part follows the value, and glides there while someone can see it: a closed
    // panel keeps its gauges, and each frame of theirs would draw the whole window. A change to
    // a shape does not make the window draw again by itself.
    property real _shown: Utils.clamp(value, 0, 1)
    Behavior on _shown { enabled: root.visible; Spring { duration: Theme.time(700) } }
    on_ShownChanged: if (visible && Window.window) Window.window.requestUpdate()

    component Arc: ShapePath {
        id: arc
        property real from: 0            // 0 to 1, along the ring
        property real to: 1
        readonly property real radius: Math.min(root.width, root.height) / 2 - root.thickness / 2

        fillColor: "transparent"
        strokeWidth: root.thickness
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: root.width / 2
            centerY: root.height / 2
            radiusX: arc.radius
            radiusY: arc.radius
            startAngle: 135 + root.sweep * arc.from
            sweepAngle: root.sweep * Math.max(0.001, arc.to - arc.from)
        }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        // The unfilled part starts a little after the fill ends.
        Arc {
            from: Math.min(1, root._shown + 0.07)
            strokeColor: root._shown < 0.93 ? Theme.accentTrack : "transparent"
        }
        Arc {
            to: root._shown
            strokeColor: root.fill
        }
    }

    Column {
        anchors.centerIn: parent
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.text
            font.pixelSize: 15
            font.bold: true
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: text !== ""
            text: root.detail
            font.pixelSize: Theme.fontSmall
            color: Theme.dim
        }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        text: root.name
        font.pixelSize: Theme.fontSmall
    }
}
