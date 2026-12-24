import QtQuick
import qs.services

// Lays its children along the bar: a row across the top, a column down the left.
Grid {
    rows: BarMode.vertical ? -1 : 1
    columns: BarMode.vertical ? 1 : -1
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
}
