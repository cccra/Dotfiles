pragma Singleton
import QtQuick
import Quickshell

// Places monitors side by side. They must not overlap, and each has to touch another, or
// the pointer could not get there. A box is { id, x, y, width, height }.
Singleton {
    id: root

    // The nearest place to where the box is, against one of the others. Within `snap` its
    // edges or middle line up with those of that other one.
    function place(box: var, others: var, snap: real): var {
        let best = null;
        let nearest = Infinity;
        for (const other of others) {
            const x = _along(box.x, box.width, other.x, other.width, snap);
            const y = _along(box.y, box.height, other.y, other.height, snap);
            const spots = [
                { x: other.x - box.width, y: y },
                { x: other.x + other.width, y: y },
                { x: x, y: other.y - box.height },
                { x: x, y: other.y + other.height }
            ];
            for (const spot of spots) {
                const moved = Object.assign({}, box, spot);
                const distance = Math.hypot(spot.x - box.x, spot.y - box.y);
                if (distance >= nearest || others.some(it => overlap(moved, it))) continue;
                best = moved;
                nearest = distance;
            }
        }
        if (best || others.length === 0) return best || box;
        return Object.assign({}, box, { x: Math.max(...others.map(it => it.x + it.width)) });
    }

    // Move the others as little as it takes to fit around one of them. The top left corner
    // of the whole is 0, 0.
    function around(boxes: var, id: string): var {
        const fixed = boxes.find(box => box.id === id) || boxes[0];
        if (!fixed) return [];
        const away = box => Math.hypot(box.x + box.width / 2 - fixed.x - fixed.width / 2,
                                       box.y + box.height / 2 - fixed.y - fixed.height / 2);
        const placed = [fixed];
        for (const box of boxes.filter(box => box !== fixed).sort((a, b) => away(a) - away(b)))
            placed.push(place(box, placed, 0));
        const left = Math.min(...placed.map(box => box.x));
        const top = Math.min(...placed.map(box => box.y));
        return placed.map(box => Object.assign({}, box, { x: box.x - left, y: box.y - top }));
    }

    function overlap(a: var, b: var): bool {
        return a.x < b.x + b.width && b.x < a.x + a.width && a.y < b.y + b.height && b.y < a.y + a.height;
    }

    // Where to go along the side of another: at least a fifth of the shorter one touches.
    function _along(at: real, length: real, otherAt: real, otherLength: real, snap: real): real {
        const share = Math.min(length, otherLength) / 5;
        const kept = Utils.clamp(at, otherAt - length + share, otherAt + otherLength - share);
        const lines = [otherAt, otherAt + otherLength - length, otherAt + (otherLength - length) / 2];
        const line = lines.sort((a, b) => Math.abs(a - at) - Math.abs(b - at))[0];
        return Math.round(Math.abs(line - at) <= snap ? line : kept);
    }
}
