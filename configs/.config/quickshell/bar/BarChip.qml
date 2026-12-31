import QtQuick
import qs.services

// A rounded group of items on the bar, placed in one of the strips of Bar.qml. It is
// dimmed over a workspace with windows, until it is in use or needs attention.
Rectangle {
    id: root

    required property Item bar           // the Bar it is on
    default property alias content: strip.data
    property alias spacing: strip.spacing
    property int padding: 0              // at both ends
    property bool alert: false           // something in it needs attention
    property bool lit: !bar.dims || hovered || grown || alert

    // Open or close a panel that grows from this chip. Bar.qml lists which ones can.
    function togglePanel(name: string) {
        bar.togglePanel(name, root);
    }

    // ── Where it is along the bar ──
    readonly property real start: parent ? (BarMode.vertical ? parent.y + y : parent.x + x) : 0
    readonly property real end: start + (BarMode.vertical ? height : width)
    property real pending: 0             // how much longer it is about to get
    property real out: 0                 // how much of it the pointer has brought out
    property real most: 0                // the most that the pointer can bring out
    // Judged along the bar only, so that it holds out to the screen edge.
    readonly property bool hovered: bar.pointer >= start && bar.pointer < end
    // A card that grows out of this chip draws its background. That is below the fade, if there
    // is one, so then the chip takes the colour of the card.
    readonly property bool grown: bar.grown.includes(root)

    implicitWidth: BarMode.vertical ? Theme.barSize : strip.implicitWidth + 2 * padding
    implicitHeight: BarMode.vertical ? strip.implicitHeight + 2 * padding : Theme.barSize
    radius: Theme.chipRadius
    color: !grown ? Theme.chip : bar.onFade ? Theme.bg : "transparent"
    bottomRightRadius: grown ? 0 : radius                      // where the card is
    bottomLeftRadius: grown && !BarMode.vertical ? 0 : radius
    topRightRadius: grown && BarMode.vertical ? 0 : radius

    BarStrip {
        id: strip
        anchors.centerIn: parent
        opacity: root.lit ? 1 : Theme.dimOpacity
        Behavior on opacity { NumberAnimation { duration: Theme.time(root.lit ? 120 : 400) } }
    }
}
