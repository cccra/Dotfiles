import QtQuick
import qs.services

// A rounded group on the bar. Sits in a Strip whose parent is the Bar. What is in it
// is dimmed over a workspace with windows, until it is in use or needs attention.
Rectangle {
    id: chip

    default property alias content: strip.data
    property alias spacing: strip.spacing
    property int padding: 0
    property real pending: 0             // how far its start has yet to move out
    // Judged along the bar only, so that it holds out to the screen edge.
    readonly property bool hovered: parent !== null && parent.parent.pointer >= start && parent.parent.pointer < end
    // Position along the bar.
    readonly property real start: parent ? (BarMode.vertical ? parent.y + y : parent.x + x) : 0
    readonly property real end: start + (BarMode.vertical ? height : width)
    // A drawer growing out of this chip draws its background.
    readonly property bool grown: parent !== null && parent.parent.grown.includes(chip)

    readonly property bool dims: parent !== null && parent.parent.dims
    property bool alert: false           // something in it needs attention
    property bool lit: !dims || hovered || grown || alert

    implicitWidth: BarMode.vertical ? Theme.barSize : strip.implicitWidth + 2 * padding
    implicitHeight: BarMode.vertical ? strip.implicitHeight + 2 * padding : Theme.barSize
    radius: Theme.chipRadius
    color: grown ? "transparent" : Theme.chip

    BarStrip {
        id: strip
        anchors.centerIn: parent
        opacity: chip.lit ? 1 : Theme.dimOpacity
        Behavior on opacity { NumberAnimation { duration: chip.lit ? 120 : 400 } }
    }
}
