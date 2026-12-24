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
            path: {
                const r = Math.min(root.width, root.height) / 2, n = root.lobes * 12;
                let s = "";
                for (let i = 0; i < n; i++) {
                    const a = i / n * 2 * Math.PI;
                    const q = r * (1 - root.depth + root.depth * Math.cos(root.lobes * a));
                    s += (i ? "L" : "M") + (root.width / 2 + q * Math.sin(a)).toFixed(2) + " " + (root.height / 2 - q * Math.cos(a)).toFixed(2);
                }
                return s + "Z";
            }
        }
    }
}
