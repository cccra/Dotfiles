import QtQuick

// A rounded group on the bar. Sits in a Strip whose parent is the Bar.
Rectangle {
    id: chip

    default property alias content: strip.data
    property alias spacing: strip.spacing
    property int padding: 0
    property real pending: 0             // how far its start has yet to move out
    readonly property bool hovered: hover.hovered
    // Position along the bar.
    readonly property real start: parent ? (Mode.vertical ? parent.y + y : parent.x + x) : 0
    readonly property real end: start + (Mode.vertical ? height : width)
    // A drawer growing out of this chip draws its background.
    readonly property bool grown: parent !== null && parent.parent.grown.includes(chip)

    implicitWidth: Mode.vertical ? Theme.barSize : strip.implicitWidth + 2 * padding
    implicitHeight: Mode.vertical ? strip.implicitHeight + 2 * padding : Theme.barSize
    radius: Theme.chipRadius
    color: grown ? "transparent" : Theme.chip

    HoverHandler { id: hover }
    Strip {
        id: strip
        anchors.centerIn: parent
    }
}
