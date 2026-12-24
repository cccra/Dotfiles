pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// How busy the computer is. The processor is read every 2 seconds, so that its graph
// has a history when the panel opens, and the disks every 2 minutes for the bar. The
// rest is read only while something shows it.
Singleton {
    id: root

    // The files of the sensors. The number after hwmon changes when the computer starts.
    readonly property string temperatureSensor: "/sys/devices/platform/coretemp.0/hwmon/hwmon*/temp1_input"
    readonly property string fanSensor: "/sys/devices/platform/thinkpad_hwmon/hwmon/hwmon*/fan1_input"

    // Processor, 0 to 1
    property real cpu: 0
    property var cores: []               // the first four cores
    property var history: []             // the last readings of `cpu`, oldest first
    readonly property int historyLength: 60

    // Memory, in GiB
    property real memoryUsed: 0
    property real memoryTotal: 1
    property real swapUsed: 0
    property real swapTotal: 0

    property real temperature: 0         // °C
    property int fan: 0                  // turns per minute
    property string load: ""             // averages of 1, 5 and 15 minutes
    property string uptime: ""

    property var processes: []           // [{ name, cpu, memory }], the busiest first
    property var disks: []               // [{ mount, used, size, part }], where part is 0 to 1
    readonly property var rootDisk: disks.find(disk => disk.mount === "/") || null

    // ── When to read what ──
    readonly property bool panelOpen: Panels.active === "system"
    onPanelOpenChanged: if (panelOpen) readForPanel()

    Timer {
        running: true
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            cpuFile.reload();
            if (root.panelOpen) root.readForPanel();
        }
    }
    Timer {
        running: true
        interval: 120000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.readDisks()
    }
    function readForPanel() {
        readSensors();
        readDisks();
        if (!processList.running) processList.running = true;
    }
    function readSensors() {
        memoryFile.reload();
        loadFile.reload();
        uptimeFile.reload();
        if (temperatureFile.path) temperatureFile.reload();
        if (fanFile.path) fanFile.reload();
    }
    function readDisks() {
        if (!diskList.running) diskList.running = true;
    }

    // ── Processor ──
    property var _lastTimes: null        // [{ idle, total }] for the whole and the first four cores
    FileView {
        id: cpuFile
        path: "/proc/stat"
        onLoaded: {
            // The first line is about all cores together, and the next ones about each.
            // They count the time since the start, so the use is in the difference
            // between two readings.
            const times = text().split("\n").slice(0, 5).map(line => {
                const counts = line.trim().split(/\s+/).slice(1).map(Number);
                return { idle: counts[3] + counts[4], total: counts.reduce((sum, count) => sum + count, 0) };
            });
            if (root._lastTimes) {
                const [all, ...cores] = times.map((now, i) => {
                    const before = root._lastTimes[i];
                    const passed = now.total - before.total;
                    return passed > 0 ? 1 - (now.idle - before.idle) / passed : 0;
                });
                root.cpu = all;
                root.cores = cores;
                root.history = [...root.history, all].slice(-root.historyLength);
            }
            root._lastTimes = times;
        }
    }

    // ── Memory ──
    FileView {
        id: memoryFile
        path: "/proc/meminfo"
        onLoaded: {
            // Lines such as "MemTotal:       16042512 kB".
            const gib = {};
            for (const line of text().split("\n")) {
                const [name, kib] = line.split(/:\s+/);
                gib[name] = parseInt(kib) / 1024 / 1024;
            }
            root.memoryTotal = gib.MemTotal;
            root.memoryUsed = gib.MemTotal - gib.MemAvailable;
            root.swapTotal = gib.SwapTotal;
            root.swapUsed = gib.SwapTotal - gib.SwapFree;
        }
    }

    // ── Sensors ──
    Process {
        running: true
        command: ["sh", "-c", "ls " + root.temperatureSensor + " " + root.fanSensor + " 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const files = text.trim().split("\n");
                temperatureFile.path = files.find(file => file.endsWith("temp1_input")) || "";
                fanFile.path = files.find(file => file.endsWith("fan1_input")) || "";
            }
        }
    }
    FileView {
        id: temperatureFile
        onLoaded: root.temperature = Number(text()) / 1000
    }
    FileView {
        id: fanFile
        onLoaded: root.fan = Number(text())
    }

    // ── Load and uptime ──
    FileView {
        id: loadFile
        path: "/proc/loadavg"
        onLoaded: root.load = text().split(" ").slice(0, 3).join("  ")
    }
    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            const minutes = Math.floor(parseInt(text()) / 60);
            const days = Math.floor(minutes / 1440);
            const hours = Math.floor(minutes % 1440 / 60);
            root.uptime = (days ? days + "d " : "") + (hours ? hours + "h " : "") + minutes % 60 + "m";
        }
    }

    // ── Lists ──
    Process {
        id: processList
        // top prints twice: first the averages since each process started, then the use
        // over the half second in between, of which awk takes the first six lines.
        command: ["sh", "-c", `top -b -n2 -d0.5 -o %CPU -w 512 | awk '
            /^ *PID/ { list++; next }
            list == 2 && count < 6 {
                name = $12
                for (i = 13; i <= NF; i++) name = name " " $i
                print name "\\t" $9 "\\t" $10
                count++
            }'`]
        stdout: StdioCollector {
            onStreamFinished: root.processes = text.trim().split("\n").filter(line => line).map(line => {
                const [name, cpu, memory] = line.split("\t");
                return { name: name, cpu: cpu, memory: memory };
            })
        }
    }
    Process {
        id: diskList
        command: ["sh", "-c", "df -h --output=target,used,size,pcent"
                              + " -x tmpfs -x devtmpfs -x efivarfs -x overlay | tail -n +2"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n").filter(line => line && !line.startsWith("/boot"));
                root.disks = lines.map(line => {
                    const [mount, used, size, percent] = line.trim().split(/\s+/);
                    return { mount: mount, used: used, size: size, part: parseInt(percent) / 100 };
                });
            }
        }
    }
}
