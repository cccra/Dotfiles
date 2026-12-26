pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Files and folders in the home folder, for the launcher. scripts/files.sh finds them by name
// and opens them. A search takes a moment, and what the last one found stays until then.
Singleton {
    id: root

    property var found: []               // [{ path, name, folder, isFolder }], last changed first

    // Find those with every word in their name. The names of short words are too many.
    function find(words: var) {
        const wanted = words.some(word => word.length > 2) ? words : [];
        if (wanted.join(" ") === _wanted.join(" ")) return;
        _wanted = wanted;
        findProcess.running = false;
        if (wanted.length) soon.restart();
        else soon.stop();
    }
    property var _wanted: []
    Timer {
        id: soon                         // once the typing pauses
        interval: 120
        onTriggered: {
            findProcess.command = [Utils.scripts + "/files.sh", "find", ...root._wanted];
            findProcess.running = true;
        }
    }
    Process {
        id: findProcess
        stdout: StdioCollector { id: lines }
        onExited: code => {
            if (code || soon.running) return;                // stopped for the next one
            root.found = lines.text.split("\n").filter(line => line).map(line => {
                const [, type, ...rest] = line.split("\t");
                const path = rest.join("\t");
                const slash = path.lastIndexOf("/");
                return { path: path, name: path.slice(slash + 1), folder: path.slice(0, slash), isFolder: type === "directory" };
            });
        }
    }

    function open(path: string) {
        Quickshell.execDetached([Utils.scripts + "/files.sh", "open", path]);
    }
}
