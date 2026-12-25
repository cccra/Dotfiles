pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The battery's charge and condition, read every 2 seconds. The firmware can miss that the
// charger is gone, and report charging at 0 W. A charge that falls all the same counts as
// discharging.
Singleton {
    id: root

    readonly property string file: "/sys/class/power_supply/BAT1/uevent"

    property int percent: 0
    property string status: ""           // Charging, Discharging, Not charging or Full
    property real watts: 0               // going in or out
    property real health: 0              // 0 to 1: how much it can hold, compared with when it was new
    property int cycles: 0
    property string timeLeft: ""         // "2h 5m left", "0h 40m to full", or "" when that is not known

    property var _readings: []           // { time, energy } of the last minute, in ms and µWh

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

    // The watts going out while the firmware reports none, or 0 when the charge holds.
    function _hiddenDrain(status: string, power: real, energy: real): real {
        const now = Date.now();
        const last = _readings[_readings.length - 1];
        // A gap is a sleep, or a stopped shell.
        const goesOn = last && now - last.time < 10000;
        if (status === "Discharging" || power > 0) {
            _readings = [];
            return 0;
        }
        _readings = (goesOn ? _readings.filter(reading => now - reading.time <= 60000) : [])
            .concat({ time: now, energy: energy });
        const span = now - _readings[0].time;
        if (span < 30000) return 0;      // the charge falls in steps, too coarse for less
        const drain = (_readings[0].energy - energy) / 1e6 / (span / 3600000);
        return drain >= 2 ? drain : 0;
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
            const energy = Number(read.ENERGY_NOW);
            const drain = root._hiddenDrain(read.STATUS, Number(read.POWER_NOW), energy);
            const power = drain > 0 ? drain * 1e6 : Number(read.POWER_NOW);
            const full = Number(read.ENERGY_FULL);
            const fullWhenNew = Number(read.ENERGY_FULL_DESIGN);

            root.percent = Number(read.CAPACITY);
            root.status = drain > 0 ? "Discharging" : read.STATUS || "";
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
