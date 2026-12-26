pragma Singleton
import QtQuick
import Quickshell

// What the launcher finds besides apps and actions, and the tags that narrow a search to one
// kind of thing: "!f invoice" finds only files. A tag can be its letter, or the start of its
// name, anywhere in the search.
//
// Each find is { kind, key, name, icon, detail, words }, like an Action, and `open` says what
// happens to it. To add a kind, give it a tag, a list and a line in `open` here, and name the
// list in `search` and `_finds` of Apps.qml.
Singleton {
    id: root

    readonly property var tags: [
        { kind: "apps", letter: "a", name: "Apps", icon: "󰀻", hint: "" },
        { kind: "settings", letter: "s", name: "Settings", icon: "󰒓", hint: "Panels, switches and the session" },
        { kind: "files", letter: "f", name: "Files", icon: "󰈔", hint: "In your home folder, by name" },
        { kind: "tasks", letter: "t", name: "Tasks", icon: "󰄲", hint: "Find one, or add one to the inbox" },
        { kind: "personal", letter: "p", name: "Personal", icon: "󰀄", hint: "Find a personal task, or add one" },
        { kind: "events", letter: "e", name: "Events", icon: "󰃭", hint: "In the coming three months" },
        { kind: "spec", letter: "d", name: Specs.name || "Documents", icon: "󰈙",
          hint: Specs.problem || "Pages, links and folders" },
        { kind: "claude", letter: "c", name: "Claude", icon: "󰚩", hint: "Start a chat or a session with what you type" },
        { kind: "web", letter: "w", name: "Web", icon: "󰖟", hint: "In the browser" }
    ]
    readonly property string webSearch: "https://duckduckgo.com/?q="

    // The words of a search without its tag, the tag, and whether one is still to be chosen.
    function read(query: string): var {
        const words = query.split(/\s+/).filter(word => word);
        const typed = words.find(word => word.startsWith("!"));
        const text = typed ? typed.slice(1).toLowerCase() : "";
        const tag = text ? tags.find(tag => tag.letter === text)
                           || tags.find(tag => tag.name.toLowerCase().startsWith(text)) : undefined;
        const found = tag !== undefined;
        return {
            tag: tag || null,
            choosing: typed === "!",
            rest: words.filter(word => !(found || typed === "!") || word !== typed).join(" ")
        };
    }

    function isFind(item: var): bool {
        return item !== null && item.kind !== undefined;
    }

    // ── What there is of each kind, besides the pages in Specs.qml ──
    readonly property var files: Files.found.map((file, place) => ({
        kind: "files", key: file.path, name: file.name, icon: file.isFolder ? "󰉋" : "󰈔",
        detail: file.folder.replace(Utils.home, "~"), words: "", depth: place
    }))
    readonly property var tasks: _taskFinds("tasks", Tasks.work)
    readonly property var personal: _taskFinds("personal", Tasks.personal)
    function _taskFinds(kind: string, tasks: var): var {
        return tasks.filter(task => !Tasks.ticked[task.id]).map((task, place) => ({
            kind: kind, key: task.id, name: task.title, icon: "󰄱",
            detail: [Utils.capitalized(task.list), task.due && "due " + _day(task.due.slice(0, 10)), ...task.tags]
                .filter(part => part).join("  ·  "),
            words: [task.list, ...task.tags].join(" "), depth: place, leads: true
        }));
    }
    readonly property var events: Calendar.coming.map((event, place) => ({
        kind: "events", key: event.day + " " + event.title, name: event.title, icon: "󰃭",
        detail: [_day(event.day), event.start, event.location].filter(part => part).join("  ·  "),
        words: [event.location, event.calendar].join(" "), day: event.day, depth: place, leads: true
    }))
    function _day(day: string): string {
        const [year, month, date] = day.split("-").map(Number);
        return Qt.formatDate(new Date(year, month - 1, date), "ddd d MMM");
    }

    // ── What is made from the search itself ──
    readonly property var tagFinds: tags.map((tag, place) => ({
        kind: "tag", key: tag.letter, name: "!" + tag.letter + "  " + tag.name, icon: tag.icon,
        detail: tag.hint, words: "", leads: true
    }))
    function web(text: string): var {
        return { kind: "web", key: "", name: text, icon: "󰖟", detail: "Search the web", words: "" };
    }
    function newTask(text: string, list: string): var {
        return { kind: "new", key: list, name: text, icon: "󰐕", words: "",
                 detail: list === "inbox" ? "Add to the inbox" : "Add to " + Utils.capitalized(list) };
    }

    // The launcher asks for what is new as it opens.
    function check() {
        Specs.check();
        Tasks.refresh();
        Calendar.readComing();
    }

    function open(find: var) {
        switch (find.kind) {
        case "spec": return Specs.open(find);
        case "files": return Files.open(find.key);
        case "claude": return Claude.open(find.url);
        case "web": return Commands.link(webSearch + encodeURIComponent(find.name));
        case "new": return Tasks.add(find.key, find.name, []);
        case "tasks":
        case "personal":
            Tasks.asked = find.key;
            return Panels.toggleOn("tasks", Panels.screen);
        case "events":
            Calendar.asked = find.day;
            return Panels.toggleOn("calendar", Panels.screen);
        }
    }
}
