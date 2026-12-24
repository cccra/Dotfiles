import QtQuick
import qs.services
import qs.widgets

// An icon with an optional label, in a chip. It turns amber under the pointer, and shows
// its `tip` once the pointer rests on it. Anything declared inside it goes between the
// icon and the label.
Item {
    id: root

    property string icon: ""
    property string label: ""
    property string tip: ""
    property color color: Theme.fg
    property bool bold: false
    property real maxLabel: Infinity     // the longest label in px, which cuts it off
    default property alias extra: extras.data

    signal clicked()
    signal rightClicked()
    signal middleClicked()
    signal scrolled(steps: int)          // above 0 is up, below 0 is down

    // Whether the bar it is on is short of room.
    readonly property bool tight: {
        let item = parent;
        while (item && !(item instanceof BarChip)) item = item.parent;
        return item !== null && item.bar.tight;
    }
    readonly property bool hovered: mouse.containsMouse
    readonly property color ink: hovered ? Theme.accent : color      // the colour now

    // For BarSlider, which moves the icon. Along the bar: the middle of the icon, and the
    // end of the room it takes.
    readonly property alias glyph: glyph
    readonly property real glyphAt: BarMode.vertical ? strip.y + glyph.y + glyph.height / 2
                                                     : strip.x + glyph.x + glyph.width / 2
    readonly property real glyphEnd: BarMode.vertical ? strip.y + glyph.y + glyph.height + 2 : strip.x + glyph.width + 3

    implicitWidth: BarMode.vertical ? Theme.barSize : strip.implicitWidth + 12
    implicitHeight: BarMode.vertical ? strip.implicitHeight + (tight ? 6 : 10) : Theme.barSize

    BarStrip {
        id: strip
        anchors.centerIn: parent
        spacing: BarMode.vertical ? (root.tight ? 1 : 2) : 5
        BarText {
            id: glyph
            visible: text !== ""
            text: root.icon
            color: root.ink
            font.pixelSize: BarMode.vertical ? 13 : 11
        }
        BarStrip {
            id: extras
            visible: children.length > 0
            spacing: 1
        }
        BarText {
            visible: text !== ""
            width: Math.min(implicitWidth, root.maxLabel)
            text: root.label
            color: root.ink
            font.bold: root.bold
            horizontalAlignment: Text.AlignHCenter
        }
    }

    WheelNotches { id: notches }
    ClickArea {
        id: mouse
        // Reach the screen edge, so the pointer can be thrown at it.
        anchors.topMargin: BarMode.vertical ? 0 : -Theme.barGap
        anchors.leftMargin: BarMode.vertical ? -Theme.barGap : 0
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onContainsMouseChanged: containsMouse ? Tooltips.enter(root) : Tooltips.leave(root)
        onClicked: event => {
            Tooltips.leave(root);
            if (event.button === Qt.RightButton) root.rightClicked();
            else if (event.button === Qt.MiddleButton) root.middleClicked();
            else root.clicked();
        }
        onWheel: event => {
            const steps = notches.take(event);
            if (steps) root.scrolled(steps);
        }
    }
}
