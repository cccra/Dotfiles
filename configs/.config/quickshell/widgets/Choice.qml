import QtQuick
import qs.services

// A setting on a line: its name, and tags for what there is to choose from.
Item {
    id: root

    property string title: ""
    property alias options: tags.options         // [{ name, label }]
    property string current: ""                  // the name of the one in use
    property var used: [current]                 // or of all those in use, where there can be more
    property alias onCard: tags.onCard
    property bool usable: true                   // faded while it is not
    signal chosen(name: string)

    implicitHeight: tags.height
    enabled: usable
    opacity: usable ? 1 : 0.35

    Txt {
        height: 22                               // as high as a tag
        text: root.title
        color: Theme.dim
    }
    Tags {
        id: tags
        x: 84
        width: parent.width - x
        used: root.used
        onChosen: name => root.chosen(name)
    }
}
