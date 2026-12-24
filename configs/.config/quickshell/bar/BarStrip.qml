import QtQuick
import qs.services

// Lays what is in it along the bar: a row across the top, a column down the left.
Grid {
    rows: BarMode.vertical ? -1 : 1      // -1: as many as it takes
    columns: BarMode.vertical ? 1 : -1
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
}
