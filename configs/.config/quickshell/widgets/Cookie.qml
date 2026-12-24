import QtQuick
import QtQuick.Shapes
import qs.services

// Material's scalloped "cookie" shape: a circle with a gentle wave around it.
Shape {
    id: root

    property int lobes: 9
    property real depth: 0.07            // of the wave, relative to the radius
    property color color: Theme.fill

    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        fillColor: root.color
        strokeWidth: -1
        PathSvg {
            // Many short lines around the middle, each to a point a little nearer or further.
            path: {
                const centerX = root.width / 2, centerY = root.height / 2;
                const radius = Math.min(centerX, centerY);
                const count = root.lobes * 12;
                const points = [];
                for (let i = 0; i < count; i++) {
                    const angle = i / count * 2 * Math.PI;
                    const away = radius * (1 - root.depth + root.depth * Math.cos(root.lobes * angle));
                    points.push((centerX + away * Math.sin(angle)).toFixed(2) + " "
                                + (centerY - away * Math.cos(angle)).toFixed(2));
                }
                return "M" + points.join("L") + "Z";
            }
        }
    }
}
