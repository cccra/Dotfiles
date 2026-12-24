pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Where the bar is: along the "top" or the "left" edge. The shellbar script stores
// the choice and passes on switches.
Singleton {
    id: root

    property string name: file.text().trim() === "left" ? "left" : "top"
    // Whether things on the bar go down instead of across. Much of bar/ looks at this.
    readonly property bool vertical: (reached || name) === "left"

    property bool hidden: false
    onHiddenChanged: reached = ""
    // While hidden, the bar comes out along the edge that the pointer reaches for:
    // "top" or "left", on one screen at a time.
    property string reached: ""
    property ShellScreen reachedOn: null

    FileView {
        id: file
        path: Utils.stateDir + "/shellbar"
        blockLoading: true
        printErrors: false
    }
}
