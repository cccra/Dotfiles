pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The battery's charge and condition, read every 2 seconds.
Singleton {
    id: root

    readonly property string file: "/sys/class/power_supply/BAT1/uevent"

    property int percent: 0
    property string status: ""           // Charging, Discharging, Not charging or Full
    property real watts: 0               // going in or out
    property real health: 0              // 0 to 1: how much it can hold, compared with when it was new
    property int cycles: 0
    property string timeLeft: ""         // "2h 5m left", "0h 40m to full", or "" when that is not known

    readonly property bool charging: status === "Charging"
    readonly property bool pluggedIn: status === "Not charging" || status === "Full"      // and not charging
    readonly property bool critical: percent <= 15 && !charging && !pluggedIn

    readonly property string icon: {
        const tens = Utils.clamp(Math.round(percent / 10), 0, 10);
        switch (status) {
        case "Charging": return ["󰢟", "󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"][tens];
        case "Discharging": return ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"][tens];
        case "Not charging": return "󱧥";
        case "Full": return "󱟢";
        default: return "󰂑";
        }
    }

    Timer {
        running: true
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: batteryFile.reload()
    }
    FileView {
        id: batteryFile
        path: root.file
        onLoaded: {
            // Lines such as POWER_SUPPLY_CAPACITY=60.
            const read = {};
            for (const line of text().split("\n")) {
                const [name, value] = line.split("=");
                read[name.replace("POWER_SUPPLY_", "")] = value;
            }
            const power = Number(read.POWER_NOW);
            const energy = Number(read.ENERGY_NOW);
            const full = Number(read.ENERGY_FULL);
            const fullWhenNew = Number(read.ENERGY_FULL_DESIGN);

            root.percent = Number(read.CAPACITY);
            root.status = read.STATUS || "";
            root.watts = power / 1e6;
            root.health = fullWhenNew ? full / fullWhenNew : 0;
            root.cycles = Number(read.CYCLE_COUNT) || 0;

            const toGo = root.charging ? full - energy : root.status === "Discharging" ? energy : 0;
            const minutes = power > 0 ? Math.round(toGo / power * 60) : 0;
            root.timeLeft = minutes <= 0 ? ""
                : Math.floor(minutes / 60) + "h " + minutes % 60 + "m" + (root.charging ? " to full" : " left");
        }
    }
}
