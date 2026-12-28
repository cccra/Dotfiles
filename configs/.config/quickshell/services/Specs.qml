pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// A specification that is published as PDFs, for the launcher: every heading in them, and the
// links and folders that go with it. The `specs` script gets and opens them, and its settings
// say which it is. Until all of that works, `problem` says what is missing.
Singleton {
    id: root

    readonly property string script: Utils.home + "/.local/bin/specs"
    readonly property string config: (Quickshell.env("XDG_CONFIG_HOME") || Utils.home + "/.config") + "/specs/config.toml"

    property var _read: ({})             // what the script prints
    readonly property string name: _read.name || ""
    readonly property bool published: !!_read.repo
    readonly property string edition: _read.edition || ""
    readonly property var links: _read.links || []         // [{ name, url, words, review, daily, app }]
    readonly property var folders: _read.folders || []     // [{ name, path }]
    readonly property bool updating: updateProcess.running
    property string error: ""            // of the last update
    // Why there are no pages, or "".
    readonly property string problem: {
        if (_missing) return "Not set up: there is no " + config.replace(Utils.home, "~");
        if (_broken) return _broken;
        if (!published || edition) return "";
        return updating ? "Getting the PDFs, which takes a minute" : error || "No PDFs here yet";
    }
    property bool _missing: false        // the settings
    property string _broken: ""          // what is wrong with them, or with the script

    // The launcher asks as it opens, as nothing says when a missing file has come.
    function check() {
        if (!name) settings.reload();
        else if (published && !edition) update(true);
    }

    // A page for each document and each heading in it. Its key has no page number, so that it
    // stays the same in the next edition.
    readonly property var pages: [].concat(...(_read.documents || []).map(file => [
        _page(file, { title: file.title, section: "", page: 1, above: [], depth: 0 }),
        ...file.headings.map(heading => _page(file, heading))
    ]))
    function _page(file: var, heading: var): var {
        const above = heading.above;
        return {
            kind: "spec",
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

    function open(page: var) {
        Quickshell.execDetached([script, "open", page.file, String(page.page)]);
    }

    // ── Reading ──
    Process {
        id: listProcess
        command: [root.script, "list"]
        stdout: StdioCollector { id: listed }
        stderr: StdioCollector { id: listError }
        onExited: code => {
            root._broken = code ? listError.text.trim().split("\n").pop() || "The specs script failed" : "";
            if (!code) root._read = Utils.parseJson(listed.text);
        }
    }
    // A program that is not there never starts, and so never exits either.
    function _list() {
        _missing = false;
        _broken = "There is no " + script.replace(Utils.home, "~") + ": run stow";
        listProcess.running = true;
    }
    FileView {
        id: settings
        path: root.config
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root._list()
        onLoadFailed: root._missing = true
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
            if (!code) root._list();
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
