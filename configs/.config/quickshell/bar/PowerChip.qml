import QtQuick
import qs.services

// Opens the power menu, windows/PowerMenu.qml.
BarChip {
    id: root

    BarItem {
        icon: "⏻"
        color: Theme.red
        tip: "Power menu"
        onClicked: Panels.toggleOn("power", root.bar.screen)
    }
}
