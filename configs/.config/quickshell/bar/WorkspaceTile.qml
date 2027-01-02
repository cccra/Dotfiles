import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.widgets

// One workspace on the bar: its number and an icon per window, in the order of its strip. The
// one on show is tinted, and filled where the keyboard is, with the icon of the window in use
// standing out from the rest. A click goes there.
Rectangle {
    id: root

    required property HyprlandWorkspace modelData        // the workspace
    required property bool tight         // the bar is short of room
    required property bool bright        // not dimmed
    required property real iconsShown    // how much of the icons, 0 to 1
    required property var iconFor        // the function that finds the icon of a window

    readonly property var windows: Strip.ordered(modelData.toplevels.values)
    readonly property bool oneInUse: focused && windows.length > 1 && windows.some(window => window.activated)
    readonly property bool urgent: modelData.urgent      // a window asks for attention
    readonly property bool focused: modelData.focused
    readonly property bool lit: modelData.active || mouse.containsMouse

    // Its length along the bar without the icons, and what they add.
    readonly property real bareLength: BarMode.vertical ? number.implicitHeight + 2 * _padding : number.implicitWidth + 8
    readonly property real iconsLength: !windows.length ? 0
        : icons.spacing + (BarMode.vertical ? icons.implicitHeight : icons.implicitWidth)
    readonly property int _padding: tight ? 3 : 5        // above the number and below the rest, down the left
    readonly property real _length: bareLength + iconsLength * iconsShown

    // Unless all is bright, the one on show is dimmed in its fill, which keeps its text
    // readable, and the rest in their text.
    readonly property color _ink: urgent ? Theme.overRed
        : focused ? Theme.ink
        : lit || windows.length ? Theme.fg : Theme.dim
    property real _strength: lit || urgent || bright ? 1 : Theme.dimOpacity
    Behavior on _strength { NumberAnimation { duration: Theme.time(200) } }

    implicitWidth: BarMode.vertical ? Theme.barSize - 4 : _length
    implicitHeight: BarMode.vertical ? _length : Theme.barSize - 4
    radius: Theme.rounded(7)
    color: {
        if (urgent) return Theme.red;
        if (focused) return Qt.alpha(Theme.fill, bright ? 1 : Theme.dimOpacity);
        // It fades from its own colour at no opacity: "transparent" is black, which shows as grey.
        return lit ? Theme.accentTrack : Qt.alpha(Theme.accentTrack, 0);
    }
    Behavior on color { ColorAnimation { duration: Theme.time(200) } }

    BarText {
        id: number
        x: BarMode.vertical ? Math.round((root.width - width) / 2) : 4
        y: BarMode.vertical ? root._padding : Math.round((root.height - height) / 2)
        text: root.modelData.name
        color: root._ink
        font.bold: root.focused
        opacity: root._strength
    }

    // The icons, which fold up against the number.
    Item {
        x: BarMode.vertical ? 0 : number.x + number.width
        y: BarMode.vertical ? number.y + number.height : 0
        width: BarMode.vertical ? root.width : root.iconsLength * root.iconsShown
        height: BarMode.vertical ? root.iconsLength * root.iconsShown : root.height
        visible: root.iconsShown > 0
        opacity: root.iconsShown * root._strength
        clip: true

        BarStrip {
            id: icons
            x: BarMode.vertical ? Math.round((root.width - width) / 2) : spacing
            y: BarMode.vertical ? spacing : Math.round((root.height - height) / 2)
            spacing: BarMode.vertical ? (root.tight ? 1 : 3) : 5
            Repeater {
                model: ScriptModel { values: root.windows }
                Item {
                    id: window
                    required property HyprlandToplevel modelData
                    readonly property string icon: root.iconFor(modelData)
                    readonly property bool drawn: icon.startsWith("M")       // an outline, not a letter of the font
                    opacity: root.oneInUse && !modelData.activated ? 0.45 : 1
                    Behavior on opacity { NumberAnimation { duration: Theme.time(200) } }
                    implicitWidth: drawn ? 10 : letter.implicitWidth
                    implicitHeight: letter.implicitHeight                    // a line of text, for an outline too

                    BarText {
                        id: letter
                        visible: !window.drawn
                        text: window.drawn ? "" : window.icon
                        color: root._ink
                        font.pixelSize: 11
                    }
                    Shape {
                        anchors.centerIn: parent
                        width: 10
                        height: 10
                        visible: window.drawn
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            scale: Qt.size(10 / 58, 10 / 58)
                            fillColor: letter.color
                            strokeWidth: -1
                            PathSvg { path: window.drawn ? window.icon : "" }
                        }
                    }
                }
            }
        }
    }

    ClickArea {
        id: mouse
        anchors.margins: -2
        onClicked: Quickshell.execDetached(["hyprctl", "eval", "swipe_to(" + root.modelData.id + ")"])
    }
}
