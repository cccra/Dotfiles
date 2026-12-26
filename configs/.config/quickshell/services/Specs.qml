pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// A specification that is published as PDFs, for the launcher: every heading in them, and the
// links and folders that go with it. The `specs` script gets and opens them, and its settings
// say which it is. Without those there is nothing here.
Singleton {
    id: root

    readonly property string script: Utils.home + "/.local/bin/specs"
    readonly property string config: (Quickshell.env("XDG_CONFIG_HOME") || Utils.home + "/.config") + "/specs/config.toml"

    property var _read: ({})             // what the script prints
    readonly property string name: _read.name || ""
    readonly property bool published: !!_read.repo
    readonly property string edition: _read.edition || ""
    readonly property var links: _read.links || []         // [{ name, url, words }]
    readonly property var folders: _read.folders || []     // [{ name, path }]
    readonly property bool updating: updateProcess.running
    property string error: ""            // of the last update

    // A page for each document and each heading in it. Its key has no page number, so that it
    // stays the same in the next edition.
    readonly property var pages: [].concat(...(_read.documents || []).map(file => [
        _page(file, { title: file.title, section: "", page: 1, above: [], depth: 0 }),
        ...file.headings.map(heading => _page(file, heading))
    ]))
    function _page(file: var, heading: var): var {
        const above = heading.above;
        return {
            key: [file.file, ...above, heading.title].join("/"),
            name: heading.title,
            icon: "󰈙",
            detail: [heading.title === file.title ? "" : file.title, "page " + heading.page,
                     ...above.slice(-1), heading.section && "§" + heading.section]
                .filter(part => part).join("  ·  "),
            words: [name, file.title, ...above].join(" "),
            // "AB-01 · Signing in" has a code, which finds it as ab01 too.
            code: (heading.title.match(/^(\S*\d\S*) · /) || ["", ""])[1],
            depth: heading.depth,
            file: file.file,
            page: heading.page
        };
    }
    function isPage(item: var): bool {
        return item !== null && item.file !== undefined && item.page !== undefined;
    }

    function open(page: var) {
        Quickshell.execDetached([script, "open", page.file, String(page.page)]);
    }

    // ── Reading ──
    Process {
        id: listProcess
        command: [root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: root._read = Utils.parseJson(text)
        }
    }
    FileView {
        path: root.config
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: listProcess.running = true
    }

    // ── New editions ──
    // The script says when there is one. Asked for, it also says when there is none.
    function update(quiet: bool) {
        if (updating) return;
        updateProcess.command = [script, "update", ...(quiet ? ["--quiet"] : [])];
        updateProcess.running = true;
    }
    Process {
        id: updateProcess
        stderr: StdioCollector { id: updateError }
        onExited: code => {
            root.error = code ? updateError.text.trim().split("\n").pop() : "";
            if (!code) listProcess.running = true;
        }
    }
    Timer {
        running: root.published
        interval: 4 * 3600 * 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.update(true)
    }
}
