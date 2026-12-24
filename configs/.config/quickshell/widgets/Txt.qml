import QtQuick
import qs.services

// Text in the shell's font and colour. What does not fit ends in "…".
Text {
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
