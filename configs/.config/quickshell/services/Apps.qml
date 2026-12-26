pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What the launcher lists: the installed applications, the actions of Actions.qml and, once
// something is typed, the pages of Specs.qml. It searches and launches them. Launches are
// counted, so that the ones used most come first. Hidden ones are left out unless asked for.
Singleton {
    id: root

    property var launches: ({})          // id -> times launched
    property var hidden: []              // ids

    function isAction(app: var): bool {
        return app instanceof Action;
    }
    // Its desktop entry id, or "action:" or "page:" and the key of one.
    function idOf(app: var): string {
        if (Specs.isPage(app)) return "page:" + app.key;
        return isAction(app) ? "action:" + app.key : app.id;
    }

    // What a search looks at, worked out once for each app, and for an action again when its
    // words change.
    readonly property var entries: [..._apps, ..._actions]
    readonly property var _apps: DesktopEntries.applications.values.map(
        app => _entry(app, [app.genericName, app.id, ...app.keywords]))
    readonly property var _actions: Actions.available.map(action => _entry(action, [action.words]))
    readonly property var _pages: Specs.pages.map(page => _entry(page, [page.words]))
    function _entry(app: var, about: var): var {
        const name = _plain(app.name);
        const parts = _split(name);
        return {
            app: app,
            id: idOf(app),
            name: name,
            parts: parts,
            initials: parts.map(part => part[0]).join(""),
            about: [].concat(...about.map(text => _split(_plain(text))))
        };
    }

    // The apps and actions that match every word of the query, best first, and then the pages.
    // Only a page whose code is typed, such as AB-01 or ab01, comes before them.
    function search(query: string, withHidden: bool): var {
        const found = _matches(entries, query, withHidden);
        if (query.trim().length < 2) return found;
        const code = _bare(query);
        const coded = /\d/.test(code) ? Specs.pages.filter(page => _bare(page.code).startsWith(code)) : [];
        const pages = _matches(_pages, query, withHidden).filter(page => !coded.includes(page));
        return [...coded, ...found, ...pages].slice(0, found.length + 50);
    }
    function _bare(text: string): string {
        return _plain(text).replace(/[^a-z0-9]/g, "");
    }
    function _matches(entries: var, query: string, withHidden: bool): var {
        const words = _plain(query).split(/\s+/).filter(word => word);
        const found = [];
        for (const entry of entries) {
            if (!withHidden && hidden.includes(entry.id)) continue;
            const scores = words.map(word => _score(entry, word));
            if (scores.includes(0)) continue;
            found.push({
                app: entry.app,
                score: scores.reduce((sum, score) => sum + score, 0),
                used: launches[entry.id] || 0
            });
        }
        found.sort((a, b) => b.score - a.score || b.used - a.used || (a.app.depth || 0) - (b.app.depth || 0)
                             || a.app.name.localeCompare(b.app.name));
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
        if (Specs.isPage(entry.app)) return 0;       // there are too many for guesses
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
        if (Specs.isPage(app)) Specs.open(app);
        else if (isAction(app)) app.run();
        else Quickshell.execDetached({
            command: app.runInTerminal ? ["kitty", ...app.command] : [...app.command],
            workingDirectory: app.workingDirectory || Utils.home
        });
        const id = idOf(app);
        launches = Object.assign({}, launches, { [id]: (launches[id] || 0) + 1 });
        stored.launches = launches;
        launchesFile.writeAdapter();
    }

    function canHide(app: var): bool {
        return app !== null && !Specs.isPage(app);
    }
    // Hide an app or action, or show it again.
    function toggleHidden(app: var) {
        if (!canHide(app)) return;
        const id = idOf(app);
        hidden = hidden.includes(id) ? hidden.filter(other => other !== id) : [...hidden, id].sort();
        hiddenFile.setText(hidden.map(id => id + "\n").join(""));
    }

    // Where the app's icon is, or "" when the icon theme has none. The others have a character.
    function icon(app: var): string {
        if (isAction(app) || Specs.isPage(app)) return "";
        return app.icon.startsWith("/") ? "file://" + app.icon : Quickshell.iconPath(app.icon, true);
    }

    // ── Files ──
    // One id per line.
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
