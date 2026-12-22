import QtQuick

// Lays its children along the bar: a row across the top, a column down the left.
Grid {
    rows: Mode.vertical ? -1 : 1
    columns: Mode.vertical ? 1 : -1
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
}
