pragma Singleton
import QtQuick
import Quickshell

// Folders and small functions that many files need.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string scripts: Quickshell.shellPath("scripts")
    // Where programs keep what they want to remember.
    readonly property string stateDir: Quickshell.env("XDG_STATE_HOME") || home + "/.local/state"

    // The value, or the nearest one that is allowed.
    function clamp(value: real, lowest: real, highest: real): real {
        return Math.max(lowest, Math.min(highest, value));
    }

    // Where a spring that is at `value` and moving at `speed` a second is after `seconds`:
    // [value, speed]. It is drawn to `goal`, the harder the higher its `pull`, which is about
    // 5 / the seconds it takes. With a `damping` of 1 it settles without going past the goal,
    // and below 1 it bounces. Something new can be asked of it halfway: it keeps its speed.
    function spring(value: real, speed: real, goal: real, pull: real, damping: real, seconds: real): var {
        const steps = Math.max(1, Math.ceil(seconds * pull / 0.05));
        const step = seconds / steps;
        for (let i = 0; i < steps; i++) {
            speed += ((goal - value) * pull * pull - 2 * damping * pull * speed) * step;
            value += speed * step;
        }
        return [value, speed];
    }

    // One of the icons, for a level from 0 to 1: the first is for the lowest.
    function iconFor(level: real, icons: var): string {
        return icons[clamp(Math.floor(level * icons.length), 0, icons.length - 1)];
    }

    // The text with its first letter in upper case.
    function capitalized(text: string): string {
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    // What a program printed as JSON, or an empty object if it is not JSON.
    function parseJson(text: string): var {
        try {
            return JSON.parse(text);
        } catch (error) {
            return {};
        }
    }

    // Text without its markup, which notifications can have.
    function plainText(text: var): string {
        return (text || "")
            .replace(/<br\s*\/?>/gi, "\n")
            .replace(/<[^>]*>/g, "")
            .replace(/&lt;/g, "<")
            .replace(/&gt;/g, ">")
            .replace(/&quot;/g, '"')
            .replace(/&(apos|#39);/g, "'")
            .replace(/&amp;/g, "&")
            .trim();
    }
}
