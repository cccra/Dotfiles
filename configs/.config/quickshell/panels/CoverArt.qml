import QtQuick
import QtQuick.Effects
import qs.services
import qs.widgets

// The cover of an album, cut to a scalloped shape and turning like a record while it
// plays. Without a picture it is a note.
Item {
    id: root

    property string source: ""           // where the picture is
    property bool shown: false           // someone can see it
    property bool turning: false

    property real _angle: 0
    NumberAnimation on _angle {
        running: root.shown
        paused: running && !root.turning
        loops: Animation.Infinite
        from: 0
        to: 360
        duration: 30000
    }

    Cookie {
        anchors.fill: parent
        color: Theme.accentSoft
        rotation: root._angle
    }
    Txt {
        visible: !cut.visible
        anchors.centerIn: parent
        text: "󰎈"
        font.pixelSize: 36
        color: Theme.accent
    }

    // The picture and the shape are not shown themselves. The effect below draws the one
    // cut to the other.
    Image {
        id: picture
        visible: false
        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: 192
        sourceSize.height: 192
    }
    Item {
        id: shape
        visible: false
        anchors.fill: parent
        layer.enabled: true
        layer.smooth: true
        layer.samples: 4
        layer.textureSize: Qt.size(width * 3, height * 3)    // for a clean edge at any angle
        Cookie { anchors.fill: parent }
    }
    MultiEffect {
        id: cut
        visible: picture.status === Image.Ready
        anchors.fill: parent
        rotation: root._angle
        source: picture
        maskEnabled: true
        maskSource: shape
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}
