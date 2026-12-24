pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The installed applications: searching them, and launching them. Launches are
// counted, so that the ones used most come first. Hidden ones are left out unless asked for.
Singleton {
    id: root

    readonly property var all: DesktopEntries.applications.values
    property var launches: ({})          // desktop entry id → times launched
    property var hidden: []              // desktop entry ids

    // What a search looks at, worked out once.
    readonly property var entries: all.map(app => {
        const name = plain(app.name), parts = split(name);
        return {
            app: app, name: name, parts: parts,
            initials: parts.map(p => p[0]).join(""),
            about: [].concat(...[app.genericName, app.id, ...app.keywords].map(s => split(plain(s))))
        };
    })

    // Entries matching every word of the query, best first.
    function search(query: string, withHidden: bool): var {
        const words = plain(query).split(/\s+/).filter(w => w);
        return entries
            .filter(e => withHidden || !hidden.includes(e.app.id))
            .map(e => ({ app: e.app, score: words.reduce((sum, w) => sum + (score(e, w) || -Infinity), 0), used: launches[e.app.id] || 0 }))
            .filter(m => m.score >= 0)
            .sort((a, b) => b.score - a.score || b.used - a.used || a.app.name.localeCompare(b.app.name))
            .map(m => m.app);
    }

    // Lower case, without accents.
    function plain(s: string): string {
        return (s || "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
    }

    function split(s: string): var {
        return s.split(/[\s\-_.,:;\/()&+]+/).filter(p => p);
    }

    // How well one word matches, or 0.
    function score(entry: var, word: string): int {
        const name = entry.name;
        if (name.startsWith(word)) return 5;
        if (entry.parts.some(p => p.startsWith(word))) return 4;
        if (name.includes(word)) return 3;
        if (entry.initials.startsWith(word)) return 3;
        if (entry.about.some(p => p.startsWith(word))) return 2;
        // Its letters in order, for names typed in haste.
        let at = 0;
        for (const c of name) if (c === word[at]) at++;
        return word.length > 1 && name[0] === word[0] && at === word.length ? 1 : 0;
    }

    function launch(app: var): void {
        launches = Object.assign({}, launches, { [app.id]: (launches[app.id] || 0) + 1 });
        file.launches = launches;
        store.writeAdapter();
        Quickshell.execDetached({
            command: app.runInTerminal ? ["kitty", ...app.command] : [...app.command],
            workingDirectory: app.workingDirectory || Quickshell.env("HOME")
        });
    }

    // Hide an app, or show it again.
    function toggleHidden(app: var): void {
        hidden = hidden.includes(app.id) ? hidden.filter(id => id !== app.id) : [...hidden, app.id].sort();
        hiddenFile.setText(hidden.map(id => id + "\n").join(""));
    }

    // Path of the app's icon, or "" when the theme has none.
    function icon(app: var): string {
        return app.icon.startsWith("/") ? "file://" + app.icon : Quickshell.iconPath(app.icon, true);
    }

    // One desktop entry id per line.
    FileView {
        id: hiddenFile
        path: Quickshell.shellPath("hidden-apps")
        blockLoading: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const ids = text().split("\n").map(id => id.trim()).filter(id => id);
            if (ids.join() !== root.hidden.join()) root.hidden = ids;     // the launcher's own writes come back here
        }
    }

    FileView {
        id: store
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/launcher.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.launches = Object.assign({}, file.launches)

        JsonAdapter {
            id: file
            property var launches: ({})
        }
    }
}
