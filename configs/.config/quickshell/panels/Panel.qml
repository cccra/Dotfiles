import QtQuick
import Quickshell
import qs.services

// The contents of one panel: a column that BarWindow shows inside a card.
Column {
    property string edge: "right"        // left | right | bottom; nothing reads it now
    property int panelWidth: 320         // of the whole card
    property bool shown: false
    property ShellScreen screen: null

    width: panelWidth - 2 * Theme.pad
    spacing: Theme.spacing
}
