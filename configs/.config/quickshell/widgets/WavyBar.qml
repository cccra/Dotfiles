import QtQuick
import QtQuick.Shapes
import qs.services

// How far a song is, to click or drag. The played part ripples while `moving`.
Item {
    id: root

    property real value: 0               // 0 to 1
    property bool moving: false
    signal moved(value: real)

    readonly property real _handleAt: 4 + (width - 8) * Utils.clamp(value, 0, 1)
    property real _swell: moving ? 3.5 : 0       // height of the waves
    Behavior on _swell { NumberAnimation { duration: Theme.time(400); easing.type: Easing.OutCubic } }
    property real _phase: 0
    NumberAnimation on _phase {
        running: root.visible && root._swell > 0
        loops: Animation.Infinite
        from: 0
        to: 2 * Math.PI
        duration: 4500
    }

    // The played part, as many short lines.
    readonly property string _wave: {
        const start = Theme.track / 2;
        const end = _handleAt - 6 - start;
        const middle = height / 2;
        const points = [];
        for (let x = start; x <= end; x += 2) {
            // The wave settles towards both ends of the line.
            const calm = Math.min(1, (x - start) / 14, (end - x) / 14);
            points.push(x + " " + (middle + _swell * calm * Math.sin(x / 5.5 - _phase)).toFixed(2));
        }
        if (!points.length) points.push("3 " + middle, "3.1 " + middle);
        return "M" + points.join("L");
    }
    on_WaveChanged: if (Window.window) Window.window.requestUpdate()

    implicitHeight: 24

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.fill
            strokeWidth: Theme.track
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root._wave }
        }
    }
    Rectangle {                          // still to play
        x: root._handleAt + 6
        width: Math.max(0, root.width - x)
        height: Theme.track
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.accentTrack
    }
    Rectangle {                          // the handle
        x: root._handleAt - width / 2
        width: mouse.pressed ? 2 : 4
        height: Theme.handle + (mouse.pressed ? 4 : 0)
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.fill
        Behavior on height { NumberAnimation { duration: Theme.time(150) } }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function seek(x: real) {
            root.moved(Utils.clamp((x - 4) / (root.width - 8), 0, 1));
        }
        onPressed: event => seek(event.x)
        onPositionChanged: event => { if (pressed) seek(event.x); }
    }
}
