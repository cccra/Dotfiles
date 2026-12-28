pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What the launcher lists: the installed applications, the actions of Actions.qml and, once
// something is typed, what Finds.qml has. It searches and launches them. Launches are
// counted, so that the ones used most come first. Hidden ones are left out unless asked for.
Singleton {
    id: root

    property var launches: ({})          // id -> times launched
    property var hidden: []              // ids

    function isAction(app: var): bool {
        return app instanceof Action;
    }
    // Its desktop entry id, or "action:" or the kind of a find, and its key.
    function idOf(app: var): string {
        if (Finds.isFind(app)) return app.kind + ":" + app.key;
        return isAction(app) ? "action:" + app.key : app.id;
    }

    // What a search looks at, worked out once for each app, and for an action again when its
    // words change.
    readonly property var entries: [..._apps, ..._actions]
    readonly property var _apps: DesktopEntries.applications.values.map(
        app => _entry(app, [app.genericName, app.id, ...app.keywords, ..._linkWords(app)]))
    // An app that a link of the specification opens in is found by the link's words too.
    function _linkWords(app: var): var {
        const link = Specs.links.find(link => link.app === app.name);
        return link ? [link.name, link.words || ""] : [];
    }
    readonly property var _actions: Actions.available.map(action => _entry(action, [action.words]))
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

    // What matches every word of the query, best first: apps and actions, then a few of each
    // kind in Finds.qml. A tag, such as !f, leaves one kind, and all of it. Personal tasks
    // are found only with theirs.
    // Only a page whose code is typed, such as AB-01 or ab01, comes before the apps.
    function search(query: string, withHidden: bool): var {
        const { tag, choosing, rest } = Finds.read(query);
        const kind = tag ? tag.kind : "";
        const has = name => !kind || kind === name;

        Files.find(has("files") ? _plain(rest).split(" ").filter(word => word) : []);
        if (choosing) return Finds.tagFinds;
        const found = _matches(entries.filter(entry => has(isAction(entry.app) ? entry.app.group : "apps")), rest, withHidden);
        if (!kind && rest.length < 2) return found;
        // All that is typed is for Claude, so it does not narrow the places to start in.
        if (kind === "claude") return [...Claude.places(rest), ...(rest ? [] : found)];
        // What is wrong with the specification comes first where its pages would be.
        if (kind === "spec") found.sort((a, b) => (b.key === "specs-problem") - (a.key === "specs-problem"));

        const code = _bare(rest);
        const coded = has("spec") && /\d/.test(code) ? Specs.pages.filter(page => _bare(page.code).startsWith(code)) : [];
        for (const [name, most] of [["tasks", 3], ["personal", 0], ["events", 3], ["spec", 12], ["files", 8]]) {
            if (!has(name) || name === "files" && !rest) continue;
            const finds = _matches(_finds[name], rest, true).filter(find => !coded.includes(find));
            found.push(...finds.slice(0, kind ? 200 : most));
        }
        if (kind === "tasks" && rest) found.push(Finds.newTask(rest, "inbox"));
        if (kind === "personal" && rest) found.push(Finds.newTask(rest, Tasks.personalList));
        if (has("web") && rest) found.push(Finds.web(rest));
        return [...coded, ...found];
    }
    // Each kind by itself, so that new files do not have the pages worked out again.
    readonly property var _finds: ({ tasks: _tasks, personal: _personal, events: _events, spec: _pages, files: _files })
    readonly property var _tasks: Finds.tasks.map(_findEntry)
    readonly property var _personal: Finds.personal.map(_findEntry)
    readonly property var _events: Finds.events.map(_findEntry)
    readonly property var _pages: Specs.pages.map(_findEntry)
    readonly property var _files: Finds.files.map(_findEntry)
    function _findEntry(find: var): var {
        return _entry(find, [find.words]);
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
        if (Finds.isFind(entry.app)) return 0;       // there are too many for guesses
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
        if (Finds.isFind(app)) return Finds.open(app);
        if (isAction(app)) app.run();
        else if (Daily.page && app === Commands.appOf(Daily.page)) Daily.open();
        else Quickshell.execDetached({
            // The class of the terminal has the program's name, by which the bar picks its icon.
            command: app.runInTerminal
                ? ["kitty", "--app-id", "kitty-" + app.command[0].split("/").pop(), ...app.command]
                : [...app.command],
            workingDirectory: app.workingDirectory || Utils.home
        });
        const id = idOf(app);
        launches = Object.assign({}, launches, { [id]: (launches[id] || 0) + 1 });
        stored.launches = launches;
        launchesFile.writeAdapter();
    }

    function canHide(app: var): bool {
        return app !== null && !Finds.isFind(app);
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
        if (isAction(app) || Finds.isFind(app)) return "";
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
