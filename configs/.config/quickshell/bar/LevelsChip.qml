import QtQuick
import qs.services

// The network, brightness, volume and battery. Resting the pointer on the brightness or
// the volume brings out a slider. A click on any of them opens quick settings.
BarChip {
    id: root

    // The slider that is out, or null.
    readonly property BarSlider slider: {
        if (brightness.held || (brightness.open && !volume.open)) return brightness;
        return volume.open ? volume : null;
    }
    pending: brightness.pending + volume.pending
    out: brightness.out + volume.out
    most: Math.max(brightness.most, volume.most)
    // The pointer on a slider is not on the bar, so a slider keeps the chip lit too.
    alert: slider !== null || Battery.critical || Network.offline

    BarItem {
        icon: Network.wired ? "󰈀"
            : Network.offline ? "󰤭"
            : Utils.iconFor(Network.strength / 100, ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"])
        color: Network.offline ? Theme.red : Theme.fg
        tip: Network.wired ? "Wired"
           : Network.offline ? "Disconnected"
           : Network.ssid + " (" + Network.strength + "%)"
        onHoveredChanged: if (hovered) Network.check()
        onClicked: root.togglePanel("quick")
        onRightClicked: Commands.wifi()
    }

    BarSlider {
        id: brightness
        chip: root
        kind: "brightness"
        icon: Utils.iconFor(Brightness.value, ["󰃞", "󰃟", "󰃝", "󰃠"])
        value: Brightness.value
        onMoved: value => Brightness.set(value)
        onScrolled: steps => Brightness.step(steps, true)
        onClicked: root.togglePanel("quick")
    }
    BarSlider {
        id: volume
        chip: root
        kind: "volume"
        icon: Audio.muted ? "󰝟" : Audio.headphones ? "󰋋" : Utils.iconFor(Audio.volume, ["󰕿", "󰖀", "󰕾"])
        color: Audio.muted ? Theme.red : Theme.fg
        value: Audio.volume
        muted: Audio.muted
        onMoved: value => Audio.setVolume(value)
        onScrolled: steps => Audio.changeVolume(steps * 0.02, true)
        onClicked: root.togglePanel("quick")
        onMiddleClicked: Audio.toggleMute()
        onRightClicked: Commands.mixer()
    }

    Connections {
        target: Brightness
        function onPushed(direction: int, held: bool) { brightness.push(direction, held); }
    }
    Connections {
        target: Audio
        function onPushed(direction: int, held: bool) { volume.push(direction, held); }
    }

    BarItem {
        id: battery
        icon: Battery.icon
        label: Battery.percent + (root.bar.tight ? "" : "%")
        color: Battery.charging || Battery.pluggedIn ? Theme.green
             : Battery.critical ? Theme.red
             : Battery.percent <= 30 ? Theme.accent : Theme.fg
        tip: (Battery.timeLeft ? Battery.timeLeft + "\n" : "") + Battery.watts.toFixed(1) + " W"
        onClicked: root.togglePanel("quick")

        // Nearly empty, it blinks. It does so without fading, which would draw the bar at
        // every frame.
        property bool faded: false
        opacity: Battery.critical && faded ? 0.35 : 1
        Timer {
            running: Battery.critical
            interval: 1000
            repeat: true
            onTriggered: battery.faded = !battery.faded
        }
    }
}
