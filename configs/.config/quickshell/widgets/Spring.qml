import QtQuick
import qs.services

// A movement that goes a little too far and settles back. For use in a Behavior:
//     Behavior on x { Spring { duration: 500 } }
NumberAnimation {
    duration: Theme.time(400)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.spring
}
