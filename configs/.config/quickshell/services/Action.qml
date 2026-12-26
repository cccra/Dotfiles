import QtQuick

// Something that the launcher can do besides starting an app. services/Actions.qml has them all.
QtObject {
    required property string key         // to count and hide it by. Keep it when the name changes
    required property string name
    property string icon: ""
    property string detail: ""           // the line below the name
    property string words: ""            // more to find it by
    property string group: "settings"    // the kind it belongs to, for the tags in Finds.qml
    property bool on: false              // a switch that is on, or a choice that is in use
    property bool available: true
    property bool confirm: false         // asks for a second Return or click
    property bool leads: false           // to a panel, which takes over from the launcher

    signal run()
}
