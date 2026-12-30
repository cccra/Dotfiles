import QtQuick
import Quickshell
import qs.services
import qs.widgets

// The monitors as they lie beside each other, each turned as its picture is. A click picks
// one, and dragging moves it: the outline shows where it will go.
Rectangle {
    id: root

    property string picked: ""           // the id of the one that the panel is about
    signal chosen(id: string)

    readonly property var boxes: Displays.draft.filter(Displays.placed).map(Displays.box)

    // ── From the desktop to this map ──
    readonly property real _wide: Math.max(1, ...boxes.map(box => box.x + box.width))
    readonly property real _high: Math.max(1, ...boxes.map(box => box.y + box.height))
    // With room around them, to drag one to another side.
    readonly property real factor: Math.min(width * 0.7 / _wide, height * 0.7 / _high)
    readonly property real _left: (width - _wide * factor) / 2
    readonly property real _top: (height - _high * factor) / 2

    property var landing: null           // the box where the dragged one will go

    radius: Theme.radiusInner
    color: Theme.surface
    clip: true

    Rectangle {
        visible: root.landing !== null
        x: root._left + (root.landing?.x ?? 0) * root.factor
        y: root._top + (root.landing?.y ?? 0) * root.factor
        width: (root.landing?.width ?? 0) * root.factor
        height: (root.landing?.height ?? 0) * root.factor
        radius: Theme.rounded(8)
        color: Theme.accentSoft
        border.color: Theme.accent
        border.width: 1
    }
    Repeater {
        // By id, so that each stays the same item while its place changes.
        model: ScriptModel { values: root.boxes.map(box => box.id) }
        Item {
            id: screen
            required property string modelData
            readonly property var monitor: Displays.get(modelData)
            readonly property var box: monitor ? Displays.box(monitor) : { x: 0, y: 0, width: 0, height: 0 }
            readonly property bool inUse: root.picked === modelData
            property real draggedX: 0
            property real draggedY: 0

            x: root._left + box.x * root.factor + draggedX
            y: root._top + box.y * root.factor + draggedY
            z: mouse.pressed ? 1 : 0
            width: box.width * root.factor
            height: box.height * root.factor
            Behavior on x { enabled: !mouse.pressed; Spring { duration: Theme.time(350) } }
            Behavior on y { enabled: !mouse.pressed; Spring { duration: Theme.time(350) } }
            Behavior on width { Spring { duration: Theme.time(350) } }
            Behavior on height { Spring { duration: Theme.time(350) } }

            // It keeps its own shape and turns within its place, the label along with it.
            Rectangle {
                id: face
                readonly property int turns: (screen.monitor?.transform ?? 0) % 4       // to the left
                readonly property bool sideways: turns % 2 === 1
                anchors.centerIn: parent
                width: (sideways ? screen.box.height : screen.box.width) * root.factor
                height: (sideways ? screen.box.width : screen.box.height) * root.factor
                rotation: -90 * turns
                Behavior on width { NumberAnimation { duration: Theme.time(350); easing.type: Easing.OutCubic } }
                Behavior on height { NumberAnimation { duration: Theme.time(350); easing.type: Easing.OutCubic } }
                Behavior on rotation {
                    RotationAnimation {
                        duration: Theme.time(350)
                        easing.type: Easing.OutCubic
                        direction: RotationAnimation.Shortest        // from the last quarter on to upright
                    }
                }

                radius: Theme.rounded(8)
                color: screen.inUse ? Theme.fill : mouse.containsMouse ? Theme.accentTrack : Theme.surfaceHi
                opacity: mouse.dragging ? 0.8 : 1
                border.color: Theme.border
                border.width: 1

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    Txt {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: screen.monitor?.label ?? ""
                        font.bold: true
                        color: screen.inUse ? Theme.ink : Theme.fg
                    }
                    Txt {
                        width: parent.width
                        visible: face.height > 40
                        horizontalAlignment: Text.AlignHCenter
                        text: screen.box.width + "×" + screen.box.height
                        font.pixelSize: Theme.fontSmall
                        color: screen.inUse ? Theme.ink : Theme.dim
                    }
                }
            }
            ClickArea {
                id: mouse
                property point from
                property bool dragging: false

                // In the map, as this moves along with the screen.
                function at(event: var): point {
                    return mapToItem(root, event.x, event.y);
                }
                function spot(): point {
                    return Qt.point(screen.box.x + screen.draggedX / root.factor, screen.box.y + screen.draggedY / root.factor);
                }
                function drop() {
                    dragging = false;
                    screen.draggedX = 0;
                    screen.draggedY = 0;
                    root.landing = null;
                }

                onPressed: event => {
                    from = at(event);
                    root.chosen(screen.modelData);
                }
                onPositionChanged: event => {
                    if (!pressed || root.boxes.length < 2) return;
                    const now = at(event);
                    if (!dragging && Math.hypot(now.x - from.x, now.y - from.y) < 5) return;
                    dragging = true;
                    screen.draggedX = now.x - from.x;
                    screen.draggedY = now.y - from.y;
                    root.landing = Displays.landing(screen.modelData, spot().x, spot().y);
                }
                onReleased: {
                    if (!dragging) return;
                    const target = spot();
                    drop();
                    Displays.move(screen.modelData, target.x, target.y);
                }
                onCanceled: drop()
            }
        }
    }
}
