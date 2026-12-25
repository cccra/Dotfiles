import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Turns the power mode to Fast when mains power is connected, and back to what it was when
// it goes. A mode that is chosen in the meantime stays.
Scope {
    id: root

    readonly property bool _mains: !UPower.onBattery
    // Both daemons have answered. Until then it looks like mains power.
    readonly property bool _ready: UPower.displayDevice.ready && PowerProfiles.hasPerformanceProfile
    on_MainsChanged: settling.restart()
    on_ReadyChanged: settling.restart()
    Timer {
        id: settling
        running: true
        interval: 1000                   // a plug can connect more than once on its way in
        onTriggered: if (root._ready && root._mains !== last.mains) root._follow()
    }

    function _follow() {
        const fast = PowerProfiles.profile === PowerProfile.Performance;
        if (_mains) {
            last.before = fast ? -1 : PowerProfiles.profile;
            if (!fast) _switch(PowerProfile.Performance, "Fast", "On mains power");
        } else {
            if (fast && last.before === PowerProfile.PowerSaver) _switch(last.before, "Saver", "On battery");
            if (fast && last.before === PowerProfile.Balanced) _switch(last.before, "Balanced", "On battery");
            last.before = -1;
        }
        last.mains = _mains;
        view.writeAdapter();
    }
    function _switch(profile: int, name: string, why: string) {
        PowerProfiles.profile = profile;
        Quickshell.execDetached(["notify-send", "-u", "low", "-a", "Power mode", name + " mode", why]);
    }

    // What was last seen, in a file, so that only a real change counts after a restart.
    FileView {
        id: view
        path: Utils.stateDir + "/mains-power.json"
        blockLoading: true
        printErrors: false

        JsonAdapter {
            id: last
            property bool mains: false
            property int before: -1      // the mode that Fast took over from, or -1
        }
    }
}
