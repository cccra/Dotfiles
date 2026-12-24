pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Whether the network cable or the Wi-Fi is connected.
Singleton {
    id: root

    // The names of this computer's network cards, as `ip link` shows them.
    readonly property string wifiDevice: "wlan0"
    readonly property string wiredDevice: "enp0s31f6"

    property bool wired: false
    property int strength: 0             // of the Wi-Fi in %, 0 when it is not connected
    property string ssid: ""             // name of the Wi-Fi network, "" when it is not connected
    readonly property bool offline: !wired && strength === 0

    // ── Cable and strength, from files that cost next to nothing to read ──
    Timer {
        running: true
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            wiredFile.reload();
            wifiFile.reload();
        }
    }
    FileView {
        id: wiredFile
        path: "/sys/class/net/" + root.wiredDevice + "/operstate"
        printErrors: false
        onLoaded: root.wired = text().trim() === "up"
    }
    FileView {
        id: wifiFile
        path: "/proc/net/wireless"
        printErrors: false
        onLoaded: {
            // A line per card: "wlan0: 0000   49.  -61.  -256 …". The second number is the quality, up to 70.
            const line = text().split("\n").find(line => line.trim().startsWith(root.wifiDevice + ":"));
            const quality = line ? parseInt(line.trim().split(/\s+/)[2]) : 0;
            root.strength = Math.min(100, Math.round(quality / 70 * 100));
        }
    }
    // The name comes and goes with the connection.
    onStrengthChanged: if ((strength > 0) !== (ssid !== "")) _readName()

    // ── Name, from iwctl ──
    // Another program can change the network, so what shows the name asks for a check.
    property real _checked: 0            // when, in ms
    function check() {
        if (Date.now() - _checked > 2000) _readName();
    }
    Timer {
        running: true
        interval: 120000
        repeat: true
        triggeredOnStart: true
        onTriggered: root._readName()
    }
    function _readName() {
        _checked = Date.now();
        if (!nameProcess.running) nameProcess.running = true;
    }
    Process {
        id: nameProcess
        command: ["timeout", "5", "iwctl", "station", root.wifiDevice, "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = text.match(/^ *Connected network +(.*?) *$/m);
                root.ssid = found ? found[1] : "";
            }
        }
    }
}
