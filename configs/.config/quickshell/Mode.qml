pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Which bar is in use: "waybar", or Quickshell's own bar along the "top" or
// "left" edge. The shellbar script stores the choice and passes on switches.
Singleton {
    id: root

    property string name: {
        const saved = file.text().trim();
        return saved === "top" || saved === "left" ? saved : "waybar";
    }
    readonly property bool bar: name !== "waybar"
    readonly property bool vertical: (reached || name) === "left"
    property bool hidden: false
    onHiddenChanged: reached = ""
    // While hidden, the bar comes out along the edge that the pointer reaches for:
    // "top" or "left", on one screen at a time.
    property string reached: ""
    property ShellScreen reachedOn: null

    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/shellbar"
        blockLoading: true
        printErrors: false
    }
}
