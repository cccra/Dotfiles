pragma Singleton
import QtQuick
import Quickshell

// The programs that the shell opens, for the bar, the panels and the launcher alike.
Singleton {
    id: root

    // Run a shell command that lives on when Quickshell stops.
    function run(command: string) {
        Quickshell.execDetached(["sh", "-c", command]);
    }

    // Open a terminal program in a floating window of this size.
    function terminal(width: int, height: int, program: string) {
        run(Utils.scripts + "/float-term.sh " + width + " " + height + " " + program);
    }

    function wifi() { terminal(400, 500, "impala"); }
    function bluetooth() { terminal(600, 400, "bluetoothctl"); }
    function mixer() { terminal(600, 400, "wiremix"); }
    function processes() { terminal(900, 600, "htop"); }

    function calendarApp() { run("$HOME/.local/bin/thunderbird-window calendar"); }
    function librivox() { run("$HOME/.local/bin/librivox"); }
    function tasksApp() { run(Tasks.script + " app"); }

    function link(url: string) { Quickshell.execDetached(["xdg-open", url]); }
    readonly property string browser: Quickshell.env("BROWSER") || "zen-browser"
    // A page by itself, in what Zen calls a blank window: its --new-window shares every tab with
    // the other windows, and keeps the page as a tab when the window closes.
    function browserWindow(url: string) { Quickshell.execDetached([browser, "--blank-window", url]); }
    readonly property var _apps: DesktopEntries.applications.values     // from the start, as they take a moment to read
    // The app that a link of the specification names, or null if it is not installed.
    function appOf(link: var): var {
        return link?.app ? _apps.find(entry => entry.name === link.app) ?? null : null;
    }
    // The page of a link opens in its app, if there is one.
    function page(url: string) {
        const app = appOf(Specs.links.find(link => link.url === url));
        if (app) {
            app.execute();
            Attention.give([app.id]);
        } else {
            browserWindow(url);
            Attention.expect([browser]);
        }
    }
    function terminalIn(folder: string) { Quickshell.execDetached(["kitty", "-1", "--directory", folder]); }

    function flipBar() { run("$HOME/.local/bin/shellbar flip"); }

    // Ending the session or leaving it, for the power menu and the launcher. The key is for
    // the menu, and the words are what else finds it in the launcher.
    readonly property var session: [
        { key: "l", icon: "󰌾", label: "Lock", words: "screen", confirm: false, command: "hyprlock" },
        { key: "s", icon: "󰒲", label: "Sleep", words: "suspend", confirm: false, command: "systemctl suspend" },
        { key: "e", icon: "󰗽", label: "Exit", words: "log out logout hyprland", confirm: true, command: "hyprshutdown" },
        { key: "r", icon: "󰜉", label: "Reboot", words: "restart", confirm: true,
          command: "hyprshutdown -t 'Restarting...' -p 'systemctl reboot'" },
        { key: "p", icon: "󰐥", label: "Power off", words: "shut down shutdown", confirm: true,
          command: "hyprshutdown -t 'Shutting down...' -p 'systemctl poweroff'" }
    ]

    // The wait gives an open panel or tooltip the time to go.
    readonly property string _wait: "sleep " + (Theme.time(200) + 100) / 1000 + "; "
    function screenshotRegion() { run(_wait + Utils.scripts + "/screenshot.sh"); }
    function screenshotMonitor() { run(_wait + Utils.scripts + "/screenshot.sh full"); }
}
