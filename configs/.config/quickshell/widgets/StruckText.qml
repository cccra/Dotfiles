import QtQuick
import qs.services

// Text with a line through it as far as `struck` goes, from 0 to 1. The line and the dimmer
// colour of what is done move across it together.
Item {
    id: root

    property string text: ""
    property int maximumLineCount: 1
    property real struck: 0

    readonly property bool _drawing: struck > 0 && struck < 1
    readonly property real _reach: struck * plain.contentWidth       // how far it has come

    implicitWidth: plain.implicitWidth
    implicitHeight: plain.implicitHeight

    component Line: Txt {
        width: root.width
        text: root.text
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        maximumLineCount: root.maximumLineCount
    }
    Item {
        visible: root.struck < 1
        x: root._drawing ? root._reach : 0
        width: root.width - x
        height: root.height
        clip: root._drawing
        Line {
            id: plain
            x: -parent.x
        }
    }
    Item {
        visible: root.struck > 0
        width: root._drawing ? root._reach : root.width
        height: root.height
        clip: root._drawing
        Line {
            font.strikeout: true
            color: Theme.dim
        }
    }
}
