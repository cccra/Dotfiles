import QtQuick
import qs.services
import qs.widgets

// A line in the list of tasks: a task, or the name of a list above its tasks.
Rectangle {
    id: root

    required property string modelData   // the id of the task, or the name of the list, which has no slash
    property bool expanded: false        // the whole title, and the notes
    property var sharedTags: []          // those that every task shown has, which are left out
    signal clicked()

    readonly property bool isHeading: !modelData.includes("/")
    readonly property var task: Tasks.byId[modelData] || { id: "", title: "", notes: "", tags: [], due: "" }
    readonly property bool done: modelData in Tasks.ticked

    readonly property string tagText: task.tags.filter(tag => !sharedTags.includes(tag)).join("  ·  ")
    // Such as "Tomorrow 14:00", "Friday" or "24 Dec 2027".
    readonly property string dueText: {
        if (!task.due) return "";
        const day = new Date(task.due.slice(0, 10) + "T00:00");
        const today = new Date(Tasks.today + "T00:00");
        const days = Math.round((day - today) / 86400000);
        const sameYear = day.getFullYear() === today.getFullYear();
        const name = days === 0 ? "Today"
            : days === 1 ? "Tomorrow"
            : days === -1 ? "Yesterday"
            : days > 1 && days < 7 ? Qt.formatDate(day, "dddd")
            : Qt.formatDate(day, sameYear ? "ddd d MMM" : "d MMM yyyy");
        const time = task.due.slice(11);
        return time ? name + " " + time : name;
    }

    // ── Ticking it off ──
    // The circle fills with a small pop, and then a line goes through the title. This is only
    // for a click on it here: one that arrives ticked looks so at once.
    property real _filled: 0             // the circle, and a little over 1 on the way
    property real _struck: 0             // the title, from 0 to 1
    property bool _byHand: false
    function _show() {
        ticking.stop();
        if (_byHand && done) return ticking.start();
        _filled = _struck = done ? 1 : 0;
    }
    onDoneChanged: _show()
    Component.onCompleted: _show()
    SequentialAnimation {
        id: ticking
        NumberAnimation {
            target: root
            property: "_filled"
            from: 0
            to: 1
            duration: Theme.time(300)
            easing.type: Easing.OutBack
            easing.overshoot: 3
        }
        NumberAnimation {
            target: root
            property: "_struck"
            from: 0
            to: 1
            duration: Theme.time(250)
            easing.type: Easing.OutCubic
        }
    }

    height: isHeading ? 30 : column.implicitHeight + 14
    radius: Theme.radiusInner
    color: !isHeading && (expanded || mouse.containsMouse) ? Theme.surface : "transparent"

    Txt {
        visible: root.isHeading
        x: Theme.cardPad
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 5
        text: Utils.capitalized(root.modelData)
        font.pixelSize: Theme.fontSmall
        font.bold: true
        color: Theme.accent
    }

    ClickArea {
        id: mouse
        visible: !root.isHeading
        onClicked: root.clicked()
    }
    IconBtn {
        id: circle
        visible: !root.isHeading
        x: 2
        y: 3
        icon: "󰄰"
        onClicked: {
            if (!root.task.id) return;
            root._byHand = true;
            Tasks.toggle(root.task);
            root._byHand = false;
        }

        // It fills up from the middle.
        Txt {
            visible: scale > 0
            anchors.centerIn: parent
            scale: root._filled
            text: "󰗠"
            font.pixelSize: circle.size * 0.5
            color: Theme.accent
        }
    }
    Column {
        id: column
        visible: !root.isHeading
        anchors.left: circle.right
        anchors.leftMargin: 6
        anchors.right: parent.right
        anchors.rightMargin: Theme.cardPad
        y: 7
        spacing: 3

        StruckText {
            width: parent.width
            text: root.task.title
            maximumLineCount: root.expanded ? 20 : 2
            struck: root._struck
        }
        Row {
            visible: root.dueText !== "" || root.tagText !== ""
            width: parent.width
            spacing: 8
            Txt {
                id: due
                visible: root.dueText !== ""
                text: "󰃭 " + root.dueText
                font.pixelSize: Theme.fontSmall
                color: root.done ? Theme.dim : Tasks.isPressing(root.task) ? Theme.red : Theme.accent
            }
            Txt {
                visible: root.tagText !== ""
                width: parent.width - (due.visible ? due.width + parent.spacing : 0)
                text: root.tagText
                textFormat: Text.PlainText
                font.pixelSize: Theme.fontSmall
                color: Theme.dim
            }
        }
        Txt {
            visible: root.expanded && text !== ""
            width: parent.width
            topPadding: 3
            text: root.task.notes
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 30
            font.pixelSize: 11
        }
    }
}
