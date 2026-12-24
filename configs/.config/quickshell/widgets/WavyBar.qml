import QtQuick
import QtQuick.Shapes
import qs.services

// Seekable progress whose played part ripples while `moving`.
Item {
    id: root

    property real value: 0               // 0..1
    property bool moving: false
    signal moved(real v)

    implicitHeight: 24
    readonly property real at: 4 + (width - 8) * Math.max(0, Math.min(1, value))
    property real swell: moving ? 3.5 : 0
    Behavior on swell { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
    property real phase: 0
    NumberAnimation on phase {
        running: root.visible && root.swell > 0
        loops: Animation.Infinite
        from: 0
        to: 2 * Math.PI
        duration: 4500
    }

    readonly property string wave: {
        const end = at - 6 - Theme.track / 2, mid = height / 2;
        let s = "";
        for (let x = Theme.track / 2; x <= end; x += 2) {
            // The wave settles towards both ends of the line.
            const calm = Math.min(1, (x - Theme.track / 2) / 14, (end - x) / 14);
            s += (s ? "L" : "M") + x + " " + (mid + swell * calm * Math.sin(x / 5.5 - phase)).toFixed(2);
        }
        return s || "M3 " + mid + "L3.1 " + mid;
    }
    onWaveChanged: if (Window.window) Window.window.requestUpdate()

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.accent
            strokeWidth: Theme.track
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.wave }
        }
    }
    Rectangle {                          // still to play
        x: root.at + 6
        width: Math.max(0, root.width - x)
        height: Theme.track
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.surfaceHi
    }
    Rectangle {                          // handle
        x: root.at - width / 2
        width: mouse.pressed ? 2 : 4
        height: Theme.handle + (mouse.pressed ? 4 : 0)
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.accent
        Behavior on height { NumberAnimation { duration: 150 } }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function seek(x) { root.moved(Math.max(0, Math.min(1, (x - 4) / (root.width - 8)))); }
        onPressed: e => seek(e.x)
        onPositionChanged: e => { if (pressed) seek(e.x); }
    }
}
