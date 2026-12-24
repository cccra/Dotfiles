import QtQuick
import qs.services

// A line to type in, with an icon before it. Anything declared inside it sits at the
// end of the line.
Rectangle {
    id: root

    property string icon: ""
    property string placeholder: ""      // shown while it is empty
    readonly property alias text: input.text
    readonly property alias input: input // to pass on keys that arrive elsewhere: Keys.forwardTo: [field.input]
    default property alias trailing: end.data

    signal keyPressed(event: var)        // set event.accepted to true to keep a key out of the text
    signal keyReleased(event: var)

    function clear() {
        input.clear();
    }
    // Have the keyboard type here.
    function takeKeyboard() {
        input.forceActiveFocus();
    }

    height: 36
    radius: Theme.radiusInner
    color: Theme.surface

    Txt {
        id: glyph
        x: Theme.cardPad
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        font.pixelSize: 16
        color: Theme.accent
    }
    TextInput {
        id: input
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.right: end.width > 0 ? end.left : parent.right
        anchors.rightMargin: end.width > 0 ? 6 : Theme.cardPad
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        color: Theme.fg
        selectionColor: Theme.fill
        selectedTextColor: Theme.ink
        font.family: Theme.font
        font.pixelSize: 13
        Keys.onPressed: event => root.keyPressed(event)
        Keys.onReleased: event => root.keyReleased(event)

        Txt {
            visible: input.text === ""
            text: root.placeholder
            color: Theme.dim
            font.pixelSize: input.font.pixelSize
        }
    }
    Row {
        id: end
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
    }
}
