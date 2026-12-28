pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Asks to open a page to start the day with, once each weekday: at login, or when the computer
// wakes up or is used again after a while. It is the link with `daily` in the settings of the
// specification (Specs.qml), and opens in its app or in a browser window of its own.
//
// The notification stays on the screen until it is clicked or closed, as it can come while the
// screen is locked. Closed, it can still be clicked in the history, and does not return that day.
Singleton {
    id: root

    readonly property int dayStarts: 5   // the hour. A late evening is not a new day yet
    readonly property var page: Specs.links.find(link => link.daily) ?? null     // { name, url }
    readonly property string _app: "Start of the day"     // what the notification is from

    onPageChanged: check()
    function check() {
        const now = new Date();
        const today = _dayOf(now);
        if (!page || !today || last.day === today) return;
        _forget();                       // that of another day
        if (now.getDay() % 6 === 0) return;
        _done(today);
        Notifs.offer(_app, page.name, "Click to open it", page.url);
    }

    // From the launcher, after which there is nothing left to ask.
    function open() {
        _forget();
        _done(_dayOf(new Date()));
        Commands.page(page.url);
    }

    function _forget() {
        for (const entry of Notifs.items.filter(entry => entry.app === _app)) Notifs.remove(entry);
    }
    // Such as "2026-03-02", or "" before it has started.
    function _dayOf(time: date): string {
        return time.getHours() < dayStarts ? "" : Qt.formatDate(time, "yyyy-MM-dd");
    }
    function _done(day: string) {
        if (!day) return;
        last.day = day;
        view.writeAdapter();
    }

    // ── When somebody comes back ──
    // The system says "PrepareForSleep (false,)" as it wakes up.
    Process {
        running: root.page !== null
        command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1",
                  "--object-path", "/org/freedesktop/login1"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("PrepareForSleep (false")) root.check();
            }
        }
    }
    // It may have stayed awake all night.
    IdleMonitor {
        enabled: root.page !== null
        timeout: 300                     // in seconds
        respectInhibitors: false
        onIsIdleChanged: if (!isIdle) root.check()
    }

    // The day it last asked, in a file, so that a restart does not count as a new one.
    FileView {
        id: view
        path: Utils.stateDir + "/daily.json"
        blockLoading: true
        printErrors: false

        JsonAdapter {
            id: last
            property string day: ""
        }
    }
}
