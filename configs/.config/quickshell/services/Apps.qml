pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The installed applications: searching them, and launching them. Launches are
// counted, so that the ones used most come first. Hidden ones are left out unless asked for.
Singleton {
    id: root

    property var launches: ({})          // desktop entry id -> times launched
    property var hidden: []              // desktop entry ids

    // What a search looks at, worked out once for each app.
    readonly property var entries: DesktopEntries.applications.values.map(app => {
        const name = _plain(app.name);
        const parts = _split(name);
        return {
            app: app,
            name: name,
            parts: parts,
            initials: parts.map(part => part[0]).join(""),
            about: [].concat(...[app.genericName, app.id, ...app.keywords].map(text => _split(_plain(text))))
        };
    })

    // The apps that match every word of the query, best first.
    function search(query: string, withHidden: bool): var {
        const words = _plain(query).split(/\s+/).filter(word => word);
        const found = [];
        for (const entry of entries) {
            if (!withHidden && hidden.includes(entry.app.id)) continue;
            const scores = words.map(word => _score(entry, word));
            if (scores.includes(0)) continue;
            found.push({
                app: entry.app,
                score: scores.reduce((sum, score) => sum + score, 0),
                used: launches[entry.app.id] || 0
            });
        }
        found.sort((a, b) => b.score - a.score || b.used - a.used || a.app.name.localeCompare(b.app.name));
        return found.map(match => match.app);
    }

    // How well one word matches an app, or 0.
    function _score(entry: var, word: string): int {
        const name = entry.name;
        if (name.startsWith(word)) return 5;
        if (entry.parts.some(part => part.startsWith(word))) return 4;
        if (name.includes(word)) return 3;
        if (entry.initials.startsWith(word)) return 3;
        if (entry.about.some(part => part.startsWith(word))) return 2;
        // Its letters in order, for names typed in haste.
        let at = 0;
        for (const letter of name) if (letter === word[at]) at++;
        return word.length > 1 && name[0] === word[0] && at === word.length ? 1 : 0;
    }

    // Lower case, without accents.
    function _plain(text: string): string {
        return (text || "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
    }
    function _split(text: string): var {
        return text.split(/[\s\-_.,:;\/()&+]+/).filter(part => part);
    }

    function launch(app: var) {
        launches = Object.assign({}, launches, { [app.id]: (launches[app.id] || 0) + 1 });
        stored.launches = launches;
        launchesFile.writeAdapter();
        Quickshell.execDetached({
            command: app.runInTerminal ? ["kitty", ...app.command] : [...app.command],
            workingDirectory: app.workingDirectory || Utils.home
        });
    }

    // Hide an app, or show it again.
    function toggleHidden(app: var) {
        hidden = hidden.includes(app.id) ? hidden.filter(id => id !== app.id) : [...hidden, app.id].sort();
        hiddenFile.setText(hidden.map(id => id + "\n").join(""));
    }

    // Where the app's icon is, or "" when the icon theme has none.
    function icon(app: var): string {
        return app.icon.startsWith("/") ? "file://" + app.icon : Quickshell.iconPath(app.icon, true);
    }

    // ── Files ──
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
        id: launchesFile
        path: Utils.stateDir + "/launcher.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.launches = Object.assign({}, stored.launches)

        JsonAdapter {
            id: stored
            property var launches: ({})
        }
    }
}
