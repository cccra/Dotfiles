import QtQuick
import qs.services
import Quickshell
import qs.widgets

// Text and icons on the bar.
Txt {
    id: root

    property point shift                 // moves it without moving its neighbours
    property bool fades: true            // a change of colour takes a moment

    font.pixelSize: 10
    font.weight: Font.Medium
    textFormat: Text.PlainText
    Behavior on color {
        enabled: root.fades
        ColorAnimation { duration: Theme.time(200) }
    }
    // The font's line box leaves room for descenders, which puts digits, capitals
    // and icons one device pixel above its middle.
    transform: Translate {
        x: root.shift.x
        y: root.shift.y + 1 / (root.QsWindow.window?.devicePixelRatio || 1)
    }
}
