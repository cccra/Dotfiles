import QtQuick
import Quickshell.Services.UPower
import qs.widgets

// The power mode, which power-profiles-daemon keeps across restarts. Shown when the
// daemon answers.
SwitchBar {
    readonly property var profiles: ({
        saver: PowerProfile.PowerSaver,
        balanced: PowerProfile.Balanced,
        performance: PowerProfile.Performance
    })

    visible: PowerProfiles.hasPerformanceProfile
    options: [
        { name: "saver", label: "󰌪 Saver" },
        { name: "balanced", label: "󰾅 Balanced" },
        { name: "performance", label: "󰓅 Fast" }
    ]
    current: Object.keys(profiles).find(name => profiles[name] === PowerProfiles.profile) || ""
    onChosen: name => PowerProfiles.profile = profiles[name]
}
