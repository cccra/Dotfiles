import QtQuick
import qs.services

// Text over several lines to type in. It grows along with the text up to `maxHeight`, and
// scrolls from there.
Rectangle {
    id: root

    property string placeholder: ""      // shown while it is empty
    property int minHeight: 36
    property int maxHeight: 200
    property alias text: input.text
    readonly property alias input: input // to pass on keys that arrive elsewhere

    signal keyPressed(event: var)        // set event.accepted to true to keep a key out of the text

    // Have the keyboard type here.
    function takeKeyboard() {
        input.forceActiveFocus();
    }

    implicitHeight: Utils.clamp(input.contentHeight + 20, minHeight, maxHeight)
    radius: Theme.radiusInner
    color: Theme.surface

    Flickable {
        id: view
        anchors.fill: parent
        anchors.leftMargin: Theme.cardPad
        anchors.rightMargin: Theme.cardPad
        anchors.topMargin: 10
        anchors.bottomMargin: 10
        clip: true
        interactive: false               // a drag selects text
        contentHeight: input.height

        TextEdit {
            id: input
            width: view.width
            height: Math.max(contentHeight, view.height)
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
            selectByMouse: true
            color: Theme.fg
            selectionColor: Theme.fill
            selectedTextColor: Theme.ink
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            Keys.onPressed: event => root.keyPressed(event)
            // Keep the line that is typed on in view.
            onCursorRectangleChanged: {
                const line = cursorRectangle;
                if (line.y < view.contentY) view.contentY = line.y;
                else if (line.y + line.height > view.contentY + view.height)
                    view.contentY = line.y + line.height - view.height;
            }

            Txt {
                visible: input.text === ""
                text: root.placeholder
                color: Theme.dim
                font.pixelSize: input.font.pixelSize
            }
        }
        SmoothScroll {
            view: view
            enabled: view.contentHeight > view.height
        }
    }
}
