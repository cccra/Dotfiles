import QtQuick
import Quickshell

Txt {
    id: root
    font.pixelSize: 10
    font.weight: Font.Medium
    textFormat: Text.PlainText
    // The font's line box leaves room for descenders, which puts digits, capitals
    // and glyphs one device pixel above its middle.
    transform: Translate { y: 1 / (root.QsWindow.window?.devicePixelRatio || 1) }
    Behavior on color { ColorAnimation { duration: 200 } }
}
