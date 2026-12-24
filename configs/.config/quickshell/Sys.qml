pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// System readings for the panels. Cheap /proc and /sys reads run every 2 s so
// the CPU graph has history when the panel opens; process and disk listings
// run while the system panel is open, and disks every 2 min for Quickshell's bar.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")

    // CPU
    property real cpu: 0                 // 0..1
    property var cpuHistory: []          // last `historyLength` samples
    readonly property int historyLength: 60
    property var cores: []               // the first four cores, each 0..1
    property var _prevStat: null

    // Memory, GiB
    property real memUsed: 0
    property real memTotal: 1
    property real swapUsed: 0
    property real swapTotal: 0

    // Sensors
    property real temp: 0                // °C
    property int fan: 0                  // RPM
    property string load: ""
    property string uptime: ""
    property real uptimeSeconds: 0

    // Battery
    property int batPct: 0
    property string batStatus: ""
    property real batWatts: 0
    property string batTime: ""
    property real batHealth: 0           // 0..1, full capacity vs design
    property int batCycles: 0

    // Backlight, 0..1
    property real brightness: 0

    // Listings (system panel only)
    property var procs: []               // [{name, cpu, mem}]
    property var disks: []               // [{mount, used, size, pct}]
    readonly property var rootDisk: disks.find(d => d.mount === "/") || null

    readonly property bool detailed: Panels.active === "system"
    readonly property bool quick: Panels.active === "quick"

    onDetailedChanged: if (detailed) refreshListings()
    function refreshListings() {
        if (!psProc.running) psProc.running = true;
        if (!dfProc.running) dfProc.running = true;
    }

    // hwmon numbering changes between boots: resolve the paths once at start.
    property string tempPath: ""
    property string fanPath: ""
    Process {
        running: true
        command: ["sh", "-c", "ls /sys/devices/platform/coretemp.0/hwmon/hwmon*/temp1_input /sys/devices/platform/thinkpad_hwmon/hwmon/hwmon*/fan1_input 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.trim().split("\n")) {
                    if (line.endsWith("temp1_input")) root.tempPath = line;
                    else if (line.endsWith("fan1_input")) root.fanPath = line;
                }
            }
        }
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            // Line 0 is the total; lines 1-4 are the first four cores.
            const now = text().split("\n").slice(0, 5).map(line => {
                const f = line.trim().split(/\s+/).slice(1).map(Number);
                return { idle: f[3] + f[4], total: f.reduce((a, b) => a + b, 0) };
            });
            if (root._prevStat) {
                const [total, ...cores] = now.map((n, i) => {
                    const dt = n.total - root._prevStat[i].total;
                    return dt > 0 ? 1 - (n.idle - root._prevStat[i].idle) / dt : 0;
                });
                root.cpu = total;
                root.cores = cores;
                const h = root.cpuHistory.slice(-(root.historyLength - 1));
                h.push(root.cpu);
                root.cpuHistory = h;
            }
            root._prevStat = now;
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            const kb = {};
            for (const line of text().split("\n")) {
                const m = line.match(/^(\w+):\s+(\d+)/);
                if (m) kb[m[1]] = Number(m[2]);
            }
            const gib = 1024 * 1024;
            root.memTotal = kb.MemTotal / gib;
            root.memUsed = (kb.MemTotal - kb.MemAvailable) / gib;
            root.swapTotal = kb.SwapTotal / gib;
            root.swapUsed = (kb.SwapTotal - kb.SwapFree) / gib;
        }
    }

    FileView {
        id: tempFile
        path: root.tempPath
        onLoaded: root.temp = Number(text()) / 1000
    }

    FileView {
        id: fanFile
        path: root.fanPath
        onLoaded: root.fan = Number(text())
    }

    FileView {
        id: loadFile
        path: "/proc/loadavg"
        onLoaded: root.load = text().split(" ").slice(0, 3).join("  ")
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            const s = Math.floor(Number(text().split(" ")[0]));
            root.uptimeSeconds = s;
            const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
            root.uptime = (d ? d + "d " : "") + (h ? h + "h " : "") + m + "m";
        }
    }

    FileView {
        id: batFile
        path: "/sys/class/power_supply/BAT1/uevent"
        onLoaded: {
            const v = {};
            for (const line of text().split("\n")) {
                const i = line.indexOf("=");
                if (i > 0) v[line.slice(13, i)] = line.slice(i + 1);   // strip POWER_SUPPLY_
            }
            const now = Number(v.ENERGY_NOW), full = Number(v.ENERGY_FULL), design = Number(v.ENERGY_FULL_DESIGN);
            const power = Number(v.POWER_NOW);
            root.batPct = Number(v.CAPACITY);
            root.batStatus = v.STATUS || "";
            root.batWatts = power / 1e6;
            root.batHealth = design ? full / design : 0;
            root.batCycles = Number(v.CYCLE_COUNT) || 0;
            let hours = 0;
            if (power > 0 && v.STATUS === "Discharging") hours = now / power;
            else if (power > 0 && v.STATUS === "Charging") hours = (full - now) / power;
            const minutes = Math.round(hours * 60);
            root.batTime = minutes > 0 ? Math.floor(minutes / 60) + "h " + minutes % 60 + "m" : "";
        }
    }

    FileView {
        id: blFile
        path: "/sys/class/backlight/intel_backlight/brightness"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.brightness = Number(text()) / root._blMax
    }
    property real _blMax: 1
    FileView {
        path: "/sys/class/backlight/intel_backlight/max_brightness"
        onLoaded: {
            root._blMax = Number(text()) || 1;
            blFile.reload();
        }
    }

    // Dragging fires many updates; apply at most one brightnessctl call per 60 ms.
    function setBrightness(v: real) {
        brightness = v;
        if (!blThrottle.running) blThrottle.start();
    }
    Timer {
        id: blThrottle
        interval: 60
        onTriggered: Panels.run("brightnessctl -q set " + Math.max(1, Math.round(root.brightness * 100)) + "%")
    }

    // Two top frames: the first reports averages since each process started,
    // the second reports usage over the 0.5 s between them.
    Process {
        id: psProc
        command: ["sh", "-c", "top -b -n2 -d0.5 -o %CPU -w 512 | awk '/^ *PID/{f++; next} f==2 && c<6 {n=$12; for(i=13;i<=NF;i++) n=n\" \"$i; print n\"\\t\"$9\"\\t\"$10; c++}'"]
        stdout: StdioCollector {
            onStreamFinished: root.procs = text.trim().split("\n").filter(l => l).map(l => {
                const [name, cpu, mem] = l.split("\t");
                return { name: name, cpu: cpu, mem: mem };
            })
        }
    }

    Process {
        id: dfProc
        command: ["sh", "-c", "df -h --output=target,used,size,pcent -x tmpfs -x devtmpfs -x efivarfs -x overlay | tail -n +2"]
        stdout: StdioCollector {
            onStreamFinished: root.disks = text.trim().split("\n").filter(l => l && !l.startsWith("/boot")).map(l => {
                const [mount, used, size, pct] = l.trim().split(/\s+/);
                return { mount: mount, used: used, size: size, pct: parseInt(pct) / 100 };
            })
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload();
            memFile.reload();
            if (root.tempPath) tempFile.reload();
            if (root.fanPath) fanFile.reload();
            loadFile.reload();
            uptimeFile.reload();
            batFile.reload();
            if (root.detailed) root.refreshListings();
        }
    }

    Timer {
        interval: 1000
        running: root.quick
        repeat: true
        triggeredOnStart: true
        onTriggered: blFile.reload()
    }

    Timer {
        interval: 120000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!dfProc.running) dfProc.running = true
    }
}
