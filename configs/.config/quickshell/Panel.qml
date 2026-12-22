import QtQuick
import Quickshell

// The contents of one panel: a column that Popup (with Waybar) or BarWindow
// (with Quickshell's bar) shows inside a card.
Column {
    property string edge: "right"        // left | center | right under Waybar, or bottom
    property int panelWidth: 320         // of the whole card
    property bool shown: false
    property ShellScreen screen: null

    width: panelWidth - 2 * Theme.pad
    spacing: Theme.spacing
}
