pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wallpapers to choose from, and the one that is set. `recolour` draws them in the
// colours of the theme and keeps what it has drawn, and `setbg` shows one.
Singleton {
    id: root

    readonly property string folder: Utils.home + "/pix/walls"
    property string current: ""          // the path of the one that is set
    // { path, light, dark }, newest first. The last two are small versions, or "" until
    // they are drawn. Two files that are a pair are one picture, with the path of the light half.
    property var pictures: []
    property int waiting: 0              // how many are still to be drawn, in the theme that is being listed
    readonly property bool loading: lister.running

    readonly property string _recolour: Utils.home + "/.local/bin/recolour"

    function set(path: string) {
        current = path;
        Quickshell.execDetached([Utils.home + "/.local/bin/setbg", path]);
    }
    // The name of its file, without what marks it as the light half of a pair.
    function title(path: string): string {
        return path.split("/").pop().replace(/-l(\.\w+)$/, "$1");
    }
    // One that is not set, or "".
    function random(): string {
        const others = pictures.filter(picture => picture.path !== current);
        return others[Math.floor(Math.random() * others.length)]?.path ?? "";
    }
    // Its place among the pictures, or -1.
    function indexOf(path: string): int {
        return pictures.findIndex(picture => picture.path === path);
    }

    // ── The list ──
    // List them again, first as they look in the given theme and then in the other.
    function check(theme: string) {
        _large = {};
        _themes = [theme, theme === "light" ? "dark" : "light"];
        _stopped = lister.running;
        if (lister.running) lister.running = false;          // the next one starts as it exits
        else _next();
    }
    property var _themes: []             // still to list
    property string _theme: ""           // being listed
    property bool _stopped: false
    property var _found: []              // what is in the folder: [{ path, small }]
    property bool _drawing: false        // all are listed, and the missing ones follow
    function _next() {
        if (!_themes.length) return;
        _theme = _themes[0];
        _themes = _themes.slice(1);
        _found = [];
        _drawing = false;
        waiting = 0;
        lister.running = true;
    }

    // What is known about the other theme stays.
    function _update() {
        const known = new Map(pictures.map(picture => [picture.path, picture]));
        pictures = _found.map(found => Object.assign(
            { path: found.path, light: "", dark: "" }, known.get(found.path), { [_theme]: found.small }));
        waiting = _found.filter(found => !found.small).length;
    }
    // One that was missing has been drawn, or is not a picture after all.
    function _draw(path: string, small: string) {
        waiting -= 1;
        if (small) pictures = pictures.map(picture =>
            picture.path === path ? Object.assign({}, picture, { [_theme]: small }) : picture);
        else pictures = pictures.filter(picture => picture.path !== path);
    }

    Process {
        id: lister
        command: [root._recolour, "--thumbs", root._theme, root.folder]
        stdout: SplitParser {
            onRead: line => {
                if (root._stopped) return;
                if (line === ".") {
                    root._update();
                    root._drawing = true;
                    return;
                }
                const [path, file] = line.split("\t");
                const small = file ? "file://" + file : "";
                if (root._drawing) root._draw(path, small);
                else root._found.push({ path: path, small: small });
            }
        }
        onExited: {
            root._stopped = false;
            root.waiting = 0;
            root._next();
        }
    }

    // ── A large one ──
    property var _large: ({})            // theme and path -> file
    property var _asked: null            // the last one asked for: { theme, path }
    property string _ready: ""       // the path to make ready for setting after that
    // The file of a large version, or "" until it is drawn.
    function large(theme: string, path: string): string {
        return _large[theme + path] || "";
    }
    function drawLarge(theme: string, path: string) {
        _asked = { theme: theme, path: path };
        _ready = path;
        if (drawer.running) {
            drawer.key = "";
            drawer.running = false;      // the new one starts as it exits
        } else {
            _drawAsked();
        }
    }
    function _drawAsked() {
        if (_asked && !large(_asked.theme, _asked.path)) {
            drawer.key = _asked.theme + _asked.path;
            drawer.command = [_recolour, "--preview", _asked.theme, _asked.path];
        } else if (_ready) {
            // As the desktop will have it, so that setting it takes no time.
            drawer.key = "";
            drawer.command = [_recolour, Theme.name, _ready];
            _ready = "";
        } else {
            return;
        }
        _asked = null;
        drawer.running = true;
    }
    Process {
        id: drawer
        property string key: ""
        stdout: StdioCollector {
            onStreamFinished: {
                const file = text.trim();
                if (file && drawer.key) root._large = Object.assign({}, root._large, { [drawer.key]: "file://" + file });
            }
        }
        onExited: root._drawAsked()
    }

    // The file that is on the desktop, as `setbg` notes it for each theme: the picture, and on the
    // second line what it was drawn as. In between it is empty for a moment.
    property string shown: ""
    FileView {
        path: (Quickshell.env("XDG_CACHE_HOME") || Utils.home + "/.cache") + "/wallpapers/last-" + Theme.name
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.shown = text().split("\n")[1] || root.shown
    }

    // Written by `setbg`.
    FileView {
        path: Utils.stateDir + "/wallpaper"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.current = text().trim()
    }
}
