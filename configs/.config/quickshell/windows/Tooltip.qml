import QtQuick
import qs.services
import qs.widgets

// The tip of a bar item, beside it.
Rectangle {
    id: root

    property Item item: null             // the BarItem, or null for no tooltip
    property real length: 0              // of the screen, along the bar

    readonly property int margin: 4      // to the ends of the screen
    readonly property point _place: {
        if (!item) return Qt.point(0, 0);
        item.x; item.width; item.height;         // looked at only to follow the item when these change
        const at = item.mapToItem(null, 0, 0);
        const away = Theme.barZone + 5;
        return BarMode.vertical
            ? Qt.point(away, Utils.clamp(at.y + (item.height - height) / 2, margin, length - height - margin))
            : Qt.point(Utils.clamp(at.x + (item.width - width) / 2, margin, length - width - margin), away);
    }

    readonly property bool present: item !== null    // the window is there for as long as this
    visible: present
    x: Math.round(_place.x)
    y: Math.round(_place.y)
    width: label.width + 16
    height: label.height + 10
    radius: Theme.rounded(8)
    color: Theme.chip                    // as see-through as the bar, whose glass it has
    border.color: Theme.border
    border.width: Math.min(1, Theme.borderWidth)     // none at 0, as for panels

    Txt {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, 300)
        text: root.item ? root.item.tip : ""
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        font.pixelSize: 11
    }
}
