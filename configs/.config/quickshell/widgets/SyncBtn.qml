import QtQuick

// A button that fetches changes, and turns while that is going on.
IconBtn {
    id: root

    property bool syncing: false

    icon: "󰑐"
    enabled: !syncing
    rotation: syncing ? 360 : 0
    RotationAnimation on rotation {
        running: root.syncing
        loops: Animation.Infinite
        from: 0
        to: 360
        duration: 900
    }
}
