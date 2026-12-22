import QtQuick

Txt {
    font.pixelSize: 10
    font.weight: Font.Medium
    textFormat: Text.PlainText
    Behavior on color { ColorAnimation { duration: 200 } }
}
