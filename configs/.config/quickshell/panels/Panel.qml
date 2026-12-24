import QtQuick
import Quickshell
import qs.services

// What all panels have in common: a column that windows/PanelCard.qml shows in a card. A
// panel is a file in this folder that starts with `Panel {`.
Column {
    property int panelWidth: 320         // of the whole card
    property bool typed: false           // something is typed in it, so it stays when the pointer leaves

    // Set by the card:
    property bool shown: false           // it is open
    property ShellScreen screen: null    // the monitor it is on
    readonly property int screenHeight: screen ? screen.height : 720

    width: panelWidth - 2 * Theme.pad
    spacing: Theme.spacing
}
