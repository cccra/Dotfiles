import QtQuick
import qs.services
import qs.widgets

// The processor over the last two minutes, with the newest reading at the right.
Rectangle {
    id: root

    property bool active: false          // draw it: someone can see it
    onActiveChanged: if (active) canvas.requestPaint()

    implicitHeight: 74
    radius: Theme.radiusInner
    color: Theme.surface

    Txt {
        x: Theme.cardPad
        y: 8
        z: 1
        text: "load " + SystemStats.load
        font.pixelSize: Theme.fontSmall
        color: Theme.dim
    }

    // A Canvas is drawn by hand, as in a web page, and only when it is asked to.
    Canvas {
        id: canvas

        readonly property var readings: SystemStats.history
        readonly property color line: Theme.accent
        onReadingsChanged: if (root.active) requestPaint()
        onLineChanged: if (root.active) requestPaint()

        anchors.fill: parent
        anchors.margins: 1
        anchors.bottomMargin: 6
        onPaint: {
            const context = getContext("2d");
            context.reset();
            if (readings.length < 2) return;

            const step = width / (SystemStats.historyLength - 1);
            const start = width - (readings.length - 1) * step;
            const drawLine = () => readings.forEach((reading, index) =>
                context.lineTo(start + index * step, height - 2 - reading * (height - 28)));

            // The area below the line, which fades out downwards.
            const gradient = context.createLinearGradient(0, 0, 0, height);
            gradient.addColorStop(0, Qt.alpha(line, 0.45));
            gradient.addColorStop(1, Qt.alpha(line, 0.02));
            context.beginPath();
            context.moveTo(start, height);
            drawLine();
            context.lineTo(width, height);
            context.closePath();
            context.fillStyle = gradient;
            context.fill();

            // The line itself.
            context.beginPath();
            drawLine();
            context.strokeStyle = line;
            context.lineWidth = 1.5;
            context.stroke();
        }
    }
}
