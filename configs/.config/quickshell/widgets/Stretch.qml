import QtQuick
import qs.services

// How a level gives when it is asked to go past its end: it stretches a little that way,
// thinner, and springs back. It does so once for each press, however long that is held. For use as
// the `transform` of what shows the level.
Scale {
    id: root

    required property Item item          // what it stretches
    property bool vertical: false        // a higher level is further up, not to the right
    property real reach: 8               // how much longer it gets, in pixels
    property real amount: 0              // how far it is stretched: down to -1 at the low end, up to 1 at the high end

    // Past the high end when this is above 0, and past the low end when it is below.
    // `held` says that it is not a new press, but one that is still held, or a wheel that turns.
    // Then it stretches only if it has not done so yet: a held key repeats sooner than _pause.
    function push(direction: int, held: bool) {
        const now = Date.now();
        const goesOn = held && Math.sign(direction) === _towards && now - _last < _pause;
        _last = now;
        if (goesOn) return;
        _towards = Math.sign(direction);
        _movement.restart();
    }
    property int _towards: 0
    property real _last: 0               // when it was last asked, in ms
    readonly property int _pause: 600
    readonly property SequentialAnimation _movement: SequentialAnimation {
        NumberAnimation { target: root; property: "amount"; to: root._towards; duration: Theme.time(90); easing.type: Easing.OutCubic }
        Spring { target: root; property: "amount"; to: 0; duration: Theme.time(600) }
    }

    readonly property real _length: Math.max(1, vertical ? item.height : item.width)
    readonly property real _longer: 1 + Math.abs(amount) * reach / _length
    readonly property real _thinner: 1 - 0.12 * Math.abs(amount)

    // The other end stays where it is.
    origin.x: vertical ? item.width / 2 : _towards > 0 ? 0 : item.width
    origin.y: !vertical ? item.height / 2 : _towards > 0 ? item.height : 0
    xScale: vertical ? _thinner : _longer
    yScale: vertical ? _longer : _thinner
}
