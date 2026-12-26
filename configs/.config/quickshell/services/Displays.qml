pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// The monitors, and changing how they are used. Changes gather in a draft. Once applied
// they go back by themselves after a while, unless they are kept: a mistake can leave
// nothing to see. ~/.config/hypr/displays.lua applies and saves them.
//
// A monitor is { id, name, label, builtIn, modes, width, height, rate, x, y, scale,
// transform, on, mirrors }. `mirrors` is the id of the one it shows a copy of, or "".
Singleton {
    id: root

    property var monitors: []            // as they are
    property string main: ""             // the id of the one with workspace 1
    property var draft: []               // as they will be
    property string draftMain: ""
    readonly property bool changed: _layout(draft, draftMain) !== _layout(monitors, main)

    // ── While trying out changes ──
    property int secondsLeft: 0
    readonly property bool trying: secondsLeft > 0
    property string _asked: ""           // the layout being tried
    property string _before: ""          // and the one to go back to

    function get(id: string): var {
        return draft.find(monitor => monitor.id === id) || null;
    }

    // Whether it has a place of its own on the desktop.
    function placed(monitor: var): bool {
        return monitor.on && monitor.mirrors === "";
    }

    // Where it is on the desktop: { id, x, y, width, height }.
    function box(monitor: var): var {
        const sideways = monitor.transform % 2 === 1;
        return {
            id: monitor.id,
            x: monitor.x,
            y: monitor.y,
            width: Math.round((sideways ? monitor.height : monitor.width) / monitor.scale),
            height: Math.round((sideways ? monitor.width : monitor.height) / monitor.scale)
        };
    }

    // ── Changing the draft ──
    function reset() {
        draft = monitors;
        draftMain = main;
    }

    // Change some of its fields, and move the others to fit.
    function edit(id: string, changes: var) {
        _arrange(draft.map(monitor => monitor.id === id ? Object.assign({}, monitor, changes) : monitor), id);
    }

    function setMode(id: string, width: int, height: int, rate: real) {
        const mode = { width: width, height: height, rate: rate };
        const scales = scalesFor(width, height);
        const scale = get(id).scale;
        if (!scales.some(it => Math.abs(it - scale) < 0.01)) mode.scale = scales[nearest(scales, scale)];
        edit(id, mode);
    }

    // Turn the picture by quarters, to the right or, below 0, to the left. Hyprland counts
    // them to the left, and from 4 for a mirrored picture, which stays so.
    function turn(id: string, quarters: int) {
        const now = get(id).transform;
        edit(id, { transform: now - now % 4 + (now % 4 - quarters + 4) % 4 });
    }

    // The last one stays on.
    function canTurnOff(id: string): bool {
        return draft.some(monitor => monitor.id !== id && placed(monitor));
    }
    function setOn(id: string, on: bool) {
        if (!on && !canTurnOff(id)) return;
        _use(monitor => monitor.id === id ? on : monitor.on, "");
    }

    // Where it would go when dropped here.
    function landing(id: string, x: real, y: real): var {
        const others = draft.filter(monitor => placed(monitor) && monitor.id !== id).map(box);
        return Arrangement.place(Object.assign(box(get(id)), { x: x, y: y }), others, 80);
    }
    function move(id: string, x: real, y: real) {
        const spot = landing(id, x, y);
        edit(id, { x: spot.x, y: spot.y });
    }

    // ── All at once ──
    readonly property var presets: {
        const found = [{ name: "extend", label: "Extend" }, { name: "mirror", label: "Mirror" }];
        if (draft.some(monitor => monitor.builtIn) && draft.some(monitor => !monitor.builtIn))
            found.push({ name: "laptop", label: "Laptop" }, { name: "external", label: "External" });
        return found;
    }
    // The one that the draft amounts to, or "".
    readonly property string preset: {
        if (draft.every(monitor => monitor.on)) {
            const copies = draft.filter(monitor => monitor.mirrors !== "").length;
            return copies === 0 ? "extend" : copies === draft.length - 1 ? "mirror" : "";
        }
        if (draft.some(monitor => monitor.mirrors !== "")) return "";
        if (draft.every(monitor => monitor.on === monitor.builtIn)) return "laptop";
        return draft.every(monitor => monitor.on !== monitor.builtIn) ? "external" : "";
    }
    function usePreset(name: string) {
        const source = get(draftMain) || draft[0];
        _use(monitor => name === "laptop" ? monitor.builtIn : name === "external" ? !monitor.builtIn : true,
             name === "mirror" ? source.id : "");
    }

    // Turn on those that `wanted` picks. With a source, the others mirror it.
    function _use(wanted: var, source: string) {
        const next = draft.map(monitor => Object.assign({}, monitor, {
            on: wanted(monitor),
            mirrors: source && monitor.id !== source && wanted(monitor) ? source : ""
        }));
        // One that joins the desktop goes beside the rest, a laptop's own screen on the left.
        const staying = next.filter(monitor => placed(monitor) && placed(get(monitor.id)));
        for (const monitor of next.filter(monitor => placed(monitor) && !placed(get(monitor.id)))) {
            const boxes = staying.map(box);
            if (boxes.length > 0) {
                const own = box(monitor);
                monitor.x = monitor.builtIn ? Math.min(...boxes.map(it => it.x)) - own.width
                                            : Math.max(...boxes.map(it => it.x + it.width));
                monitor.y = Math.min(...boxes.map(it => it.y));
            }
            staying.push(monitor);
        }
        _arrange(next, staying[0]?.id ?? "");
    }

    function _arrange(next: var, fixed: string) {
        const boxes = Arrangement.around(next.filter(placed).map(box), fixed);
        draft = next.map(monitor => {
            const spot = boxes.find(it => it.id === monitor.id);
            return spot ? Object.assign({}, monitor, { x: spot.x, y: spot.y }) : monitor;
        });
    }

    // ── What a monitor can do ──
    // Largest first: [{ width, height, rates }].
    function resolutions(monitor: var): var {
        const found = [];
        for (const mode of monitor.modes) {
            const same = found.find(it => it.width === mode.width && it.height === mode.height);
            if (!same) found.push({ width: mode.width, height: mode.height, rates: [mode.rate] });
            else if (!same.rates.includes(mode.rate)) same.rates.push(mode.rate);
        }
        for (const it of found) it.rates.sort((a, b) => b - a);
        return found.sort((a, b) => b.width * b.height - a.width * a.height);
    }

    // Hyprland takes a scale only if it leaves a whole number of pixels each way, and
    // counts scales in steps of 1/120.
    function scalesFor(width: int, height: int): var {
        const steps = [120, 144, 150, 160, 180, 192, 200, 225, 240, 288, 300, 320, 360];
        const fitting = steps.filter(step => step === 120
            || (width * 120 % step === 0 && height * 120 % step === 0 && Math.min(width, height) * 120 / step >= 600));
        return fitting.map(step => step / 120);
    }

    // Which of these scales is closest to this one: its index.
    function nearest(scales: var, scale: real): int {
        return scales.reduce((best, it, index) => Math.abs(it - scale) < Math.abs(scales[best] - scale) ? index : best, 0);
    }

    // ── Applying ──
    function apply() {
        if (!changed || trying) return;
        _before = _layout(monitors, main);
        _asked = _layout(draft, draftMain);
        secondsLeft = 15;
        _call("apply", _asked);
    }
    function keep() {
        if (!trying) return;
        secondsLeft = 0;
        _call("save", _asked);
    }
    function goBack() {
        if (!trying) return;
        secondsLeft = 0;
        _call("apply", _before);
    }
    Timer {
        running: root.trying
        interval: 1000
        repeat: true
        onTriggered: root.secondsLeft === 1 ? root.goBack() : root.secondsLeft--
    }

    // Monitors that go take the panel with them, and it has the question whether to keep this.
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (root.trying) reopening.restart();
        }
    }
    Timer {
        id: reopening
        interval: 500
        onTriggered: if (root.trying && Panels.active !== "displays") Panels.toggle("displays")
    }

    // The layout as hypr/displays.lua takes it. JSON strings are also Lua strings.
    function _layout(monitors: var, main: string): string {
        const rules = monitors.map(monitor => "{ " + [
            `output = ${JSON.stringify(monitor.id)}`,
            `mode = "${monitor.width}x${monitor.height}@${monitor.rate}"`,
            `position = "${monitor.x}x${monitor.y}"`,
            `scale = ${monitor.scale.toFixed(6)}`,
            `transform = ${monitor.transform}`,
            `mirror = ${JSON.stringify(monitor.mirrors)}`,
            `disabled = ${!monitor.on}`
        ].join(", ") + " }");
        if (main) rules.push(`main = ${JSON.stringify(main)}`);
        return `{ ${rules.join(", ")} }`;
    }
    function _call(name: string, layout: string) {
        caller.exec(["hyprctl", "eval", `displays.${name}(${layout})`]);
    }
    Process {
        id: caller
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "ok") console.warn("displays:", text.trim());
                looking.restart();
            }
        }
    }

    // ── Reading ──
    function check() {
        reader.running = true;
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["monitoradded", "monitorremoved", "configreloaded"].includes(event.name)) looking.restart();
        }
    }
    // Several events come together, and the change takes a moment.
    Timer {
        id: looking
        interval: 700
        onTriggered: root.check()
    }
    Component.onCompleted: check()
    Process {
        id: reader
        command: ["sh", "-c", "hyprctl -j monitors all | jq -c .; hyprctl -j workspacerules | jq -c ."]
        stdout: StdioCollector {
            onStreamFinished: {
                const [found, rules] = text.trim().split("\n").map(Utils.parseJson);
                if (Array.isArray(found) && Array.isArray(rules)) root._read(found, rules);
            }
        }
    }
    function _read(found: var, rules: var) {
        found = found.filter(it => it.name !== "FALLBACK");
        // The same on every port, unless it has no description or two share it.
        const idOf = it => it.description && found.filter(other => other.description === it.description).length === 1
            ? "desc:" + it.description : it.name;
        monitors = found.map(it => {
            const modes = it.availableModes.map(mode => {
                const [width, height, rate] = mode.replace("Hz", "").split(/[x@]/).map(Number);
                return { width: width, height: height, rate: rate };
            });
            const same = modes.filter(mode => mode.width === it.width && mode.height === it.height);
            const nearest = same.sort((a, b) => Math.abs(a.rate - it.refreshRate) - Math.abs(b.rate - it.refreshRate))[0];
            const mode = nearest || (it.width > 0 ? { width: it.width, height: it.height, rate: it.refreshRate } : modes[0]);
            const source = found.find(other => String(other.id) === String(it.mirrorOf) || other.name === it.mirrorOf);
            const builtIn = /^(eDP|LVDS|DSI)/.test(it.name);
            return {
                id: idOf(it),
                name: it.name,
                label: builtIn ? "Laptop" : it.model || it.name,
                builtIn: builtIn,
                modes: modes,
                width: mode.width,
                height: mode.height,
                rate: mode.rate,
                x: it.x,
                y: it.y,
                scale: it.scale > 0 ? it.scale : 1,
                transform: it.transform,
                on: !it.disabled,
                mirrors: source ? idOf(source) : ""
            };
        });
        const rule = rules.find(it => it.workspaceString === "1" && it.monitor);
        const first = rule && found.find(it => it.name === rule.monitor
            || (rule.monitor.startsWith("desc:") && it.description.startsWith(rule.monitor.slice(5))));
        main = first ? idOf(first) : "";
        reset();
    }
}
