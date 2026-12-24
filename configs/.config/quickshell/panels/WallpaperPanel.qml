import QtQuick
import qs.services
import qs.widgets

// The wallpapers, as they look in light or dark. A click shows a large one, with a button
// to set it. It then shows in the colours of the theme that the desktop has.
//
// Keys: the arrows move the selection, Return shows it large, and R picks a random one.
// While one is large, Left and Right go to the others, Return sets it and Esc goes back.
Panel {
    id: root

    readonly property int columns: 3     // wallpapers in a row
    property string theme: "dark"        // the one that they are shown in
    property string chosen: ""           // the path of the large one, or "" for the list
    property int selected: -1            // the place of the selection in the list

    onShownChanged: {
        if (!shown) return;
        chosen = "";
        selected = -1;
        theme = Theme.name;
        Wallpapers.check(theme);
    }
    Connections {
        target: Theme
        enabled: root.shown
        function onNameChanged() { root.theme = Theme.name; }
    }

    function choose(path: string) {
        if (!path) return;
        chosen = path;
        selected = Wallpapers.indexOf(path);
        grid.positionViewAtIndex(selected, GridView.Contain);
    }
    function step(by: int) {
        const count = Wallpapers.pictures.length;
        if (count) choose(Wallpapers.pictures[(Wallpapers.indexOf(chosen) + by + count) % count].path);
    }
    function confirm() {
        Wallpapers.set(chosen);
        Panels.close();                  // the large one stays in it as it closes
    }
    onChosenChanged: _drawLarge()
    onThemeChanged: _drawLarge()
    function _drawLarge() {
        if (chosen) Wallpapers.drawLarge(theme, chosen);
    }

    panelWidth: chosen ? 760 : 520

    Keys.onPressed: event => {
        const key = event.key;
        const isReturn = [Qt.Key_Return, Qt.Key_Enter].includes(key);
        if (key === Qt.Key_R) choose(Wallpapers.random());
        else if (chosen) {
            if (key === Qt.Key_Left) step(-1);
            else if (key === Qt.Key_Right) step(1);
            else if (key === Qt.Key_Escape) chosen = "";
            else if (isReturn && !event.isAutoRepeat) confirm();
            else return;
        }
        else if (key === Qt.Key_Left) grid.select(-1);
        else if (key === Qt.Key_Right) grid.select(1);
        else if (key === Qt.Key_Up) grid.select(-columns);
        else if (key === Qt.Key_Down) grid.select(columns);
        else if (isReturn && !event.isAutoRepeat && selected >= 0)
            choose(Wallpapers.pictures[selected].path);
        else return;
        event.accepted = true;
    }

    PanelHeader {
        title: root.chosen ? Wallpapers.title(root.chosen) : "Wallpaper"
        backTo: root.chosen ? "" : "quick"           // Cancel goes back to the list
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            visible: Wallpapers.waiting > 0
            text: "Drawing " + Wallpapers.waiting
            font.pixelSize: Theme.fontSmall
            color: Theme.dim
        }
        IconBtn {
            icon: "󰒝"
            enabled: Wallpapers.pictures.length > 1
            onClicked: root.choose(Wallpapers.random())
        }
    }

    // ── The list ──
    EmptyNote {
        visible: Wallpapers.pictures.length === 0
        text: Wallpapers.loading ? "Looking for wallpapers…" : "No pictures in " + Wallpapers.folder.replace(Utils.home, "~")
    }
    GridView {
        id: grid

        // Move the selection, from the wallpaper that is set at first.
        function select(by: int) {
            if (!count) return;
            const from = root.selected >= 0 ? root.selected : Wallpapers.indexOf(Wallpapers.current);
            const to = from < 0 ? 0 : from + by;
            if (to < 0 || to >= count) return;
            root.selected = to;
            positionViewAtIndex(to, GridView.Contain);
        }

        visible: count > 0 && !root.chosen
        // The gap after the last column hangs over the edge.
        width: parent.width + Theme.gap
        cellWidth: Math.floor(width / root.columns)
        cellHeight: Math.round((cellWidth - Theme.gap) * 9 / 16) + Theme.gap
        height: Math.min(Math.ceil(count / root.columns) * cellHeight - Theme.gap, Math.round(root.screenHeight * 0.55))
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightFollowsCurrentItem: false
        model: Wallpapers.pictures.length

        delegate: Item {
            id: cell

            required property int index
            readonly property var entry: Wallpapers.pictures[index] || null
            readonly property bool isSet: entry !== null && entry.path === Wallpapers.current
            readonly property bool isSelected: index === root.selected || mouse.containsMouse

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                width: parent.width - Theme.gap
                height: parent.height - Theme.gap
                color: Theme.surface

                Txt {
                    anchors.centerIn: parent
                    visible: picture.status !== Image.Ready
                    text: "󰋩"
                    font.pixelSize: 24
                    color: Theme.dim
                }
                Image {
                    id: picture
                    anchors.fill: parent
                    source: cell.entry?.[root.theme] ?? ""
                    asynchronous: true
                    retainWhileLoading: true
                    fillMode: Image.PreserveAspectCrop
                }
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.width: cell.isSet ? 3 : cell.isSelected ? 2 : 0
                    border.color: cell.isSet ? Theme.fill : Theme.fg
                }
                ClickArea {
                    id: mouse
                    onClicked: root.choose(cell.entry.path)
                }
            }
        }
        SmoothScroll {
            view: grid
            notch: grid.cellHeight
        }
    }

    // ── A large one ──
    // Cut to the shape of the monitor, as the wallpaper will be.
    Item {
        visible: root.chosen !== ""
        width: parent.width
        height: Math.round(Math.min(width * shape, root.screenHeight * 0.6))
        readonly property real shape: root.screen ? root.screen.height / root.screen.width : 9 / 16

        Rectangle {
            anchors.centerIn: parent
            width: Math.round(parent.height / parent.shape)
            height: parent.height
            color: Theme.surface
            clip: true

            readonly property var entry: Wallpapers.pictures[Wallpapers.indexOf(root.chosen)] || null
            readonly property string large: Wallpapers.large(root.theme, root.chosen)
            readonly property bool plays: large.endsWith(".gif")

            // The small one, until the large one is there.
            Image {
                anchors.fill: parent
                source: parent.entry?.[root.theme] ?? ""
                fillMode: Image.PreserveAspectCrop
            }
            Image {
                anchors.fill: parent
                source: parent.plays ? "" : parent.large
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
            }
            AnimatedImage {
                anchors.fill: parent
                source: parent.plays ? parent.large : ""
                playing: root.shown
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
            }
        }
    }

    SwitchBar {
        width: parent.width
        options: [
            { name: "light", label: "󰖙  Preview light" },
            { name: "dark", label: "󰖔  Preview dark" }
        ]
        current: root.theme
        onChosen: name => root.theme = name
    }

    Item {
        visible: root.chosen !== ""
        width: parent.width
        height: buttons.height

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            IconBtn { icon: "󰅁"; onClicked: root.step(-1) }
            IconBtn { icon: "󰅂"; onClicked: root.step(1) }
        }
        Row {
            id: buttons
            anchors.right: parent.right
            spacing: Theme.gap
            TextBtn {
                label: "Cancel"
                onClicked: root.chosen = ""
            }
            TextBtn {
                label: "Set wallpaper"
                highlight: true
                onClicked: root.confirm()
            }
        }
    }
}
