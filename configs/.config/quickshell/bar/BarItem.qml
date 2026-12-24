import QtQuick
import qs.services

// A glyph with an optional label, and anything declared inside it between the
// two. Turns amber under the pointer.
Item {
    id: item

    property string icon: ""
    property string label: ""
    property real maxLabel: Infinity     // longest label, in px
    property color color: Theme.fg
    property bool bold: false
    property alias glyph: glyph
    // Along the bar: the middle of the glyph, and the end of the room it takes.
    readonly property real glyphAt: BarMode.vertical ? strip.y + glyph.y + glyph.height / 2 : strip.x + glyph.x + glyph.width / 2
    readonly property real glyphEnd: BarMode.vertical ? height - 1 : strip.x + glyph.width + 3
    property string tip: ""
    default property alias extra: extras.data
    readonly property bool hovered: mouse.containsMouse
    signal clicked()
    signal rightClicked()
    signal middleClicked()
    signal scrolled(int step)            // 1 up, -1 down

    readonly property color ink: hovered ? Theme.accent : color
    implicitWidth: BarMode.vertical ? Theme.barSize : strip.implicitWidth + 12
    implicitHeight: BarMode.vertical ? strip.implicitHeight + 6 : Theme.barSize

    BarStrip {
        id: strip
        anchors.centerIn: parent
        spacing: BarMode.vertical ? 1 : 5
        BarText {
            id: glyph
            visible: text !== ""
            text: item.icon
            color: item.ink
            font.pixelSize: BarMode.vertical ? 13 : 11
        }
        BarStrip {
            id: extras
            visible: children.length > 0
            spacing: 1
        }
        BarText {
            visible: text !== ""
            width: Math.min(implicitWidth, item.maxLabel)
            text: item.label
            color: item.ink
            font.bold: item.bold
            horizontalAlignment: Text.AlignHCenter
        }
    }

    MouseArea {
        id: mouse
        property int turned: 0
        anchors.fill: parent
        // Reach the screen edge, so the pointer can be thrown at it.
        anchors.topMargin: BarMode.vertical ? 0 : -Theme.barGap
        anchors.leftMargin: BarMode.vertical ? -Theme.barGap : 0
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onContainsMouseChanged: containsMouse ? Tooltips.enter(item) : Tooltips.leave(item)
        onClicked: e => {
            Tooltips.leave(item);
            if (e.button === Qt.RightButton) item.rightClicked();
            else if (e.button === Qt.MiddleButton) item.middleClicked();
            else item.clicked();
        }
        // Touchpads send many small steps; count them up to one notch of a wheel.
        onWheel: e => {
            turned += e.angleDelta.y;
            while (Math.abs(turned) >= 120) {
                const step = Math.sign(turned);
                turned -= step * 120;
                item.scrolled(step);
            }
        }
    }
}
