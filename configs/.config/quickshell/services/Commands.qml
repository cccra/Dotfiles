pragma Singleton
import QtQuick
import Quickshell

// The programs that the shell opens, for the bar and the panels alike.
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
    function tasksApp() { run(Tasks.script + " app"); }

    // The wait gives an open panel or tooltip the time to go.
    readonly property string _wait: "sleep " + (Theme.time(200) + 100) / 1000 + "; "
    function screenshotRegion() { run(_wait + Utils.scripts + "/screenshot.sh"); }
    function screenshotMonitor() { run(_wait + Utils.scripts + "/screenshot.sh full"); }
}
