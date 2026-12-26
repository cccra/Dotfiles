pragma Singleton
import QtQuick
import Quickshell

// Starts sessions in the Claude app, for the launcher: "!c fix the header" offers the places
// below, and the app opens there with the words filled in, to be sent with Return. These are
// the app's own links: https://support.claude.com/en/articles/14729294
Singleton {
    id: root

    // Code can start in the folders that go with the specification, in ~/.config/specs/config.toml.
    readonly property var _places: [
        { key: "chat", name: "Chat", icon: "󰭹", detail: "New chat", link: "claude.ai/new" },
        ...Specs.folders.map(folder => ({
            key: "code:" + folder.name, name: "Code in " + folder.name, icon: "󰅩",
            detail: "New session in " + folder.path.replace(Utils.home, "~"), link: "code/new", folder: folder.path
        })),
        { key: "code", name: "Code", icon: "󰅩", detail: "New session, in a folder you choose there", link: "code/new" },
        { key: "cowork", name: "Cowork", icon: "󰃖", detail: "New task", link: "cowork/new" }
    ]

    // The places as finds, which carry the words to start with.
    function places(text: string): var {
        return _places.map(place => ({
            kind: "claude", key: place.key, name: place.name, icon: place.icon, words: "",
            detail: text ? place.detail + "  ·  “" + text + "”" : place.detail,
            url: _url(place, text)
        }));
    }
    function _url(place: var, text: string): string {
        const values = [["q", text], ["folder", place.folder]].filter(([name, value]) => value)
            .map(([name, value]) => name + "=" + encodeURIComponent(value));
        return "claude://" + place.link + (values.length ? "?" + values.join("&") : "");
    }

    // The sessions that wait for an answer, as in the menu of the app's own icon.
    function waiting() {
        open("claude://code/needs-input?source=desktop_action");
    }

    // As Super + A starts it, for when it is not running yet: without the keyring it forgets the
    // sign-in.
    function open(url: string) {
        Attention.expect(["claude"]);
        Quickshell.execDetached(["claude-desktop", "--password-store=gnome-libsecret", url]);
    }
}
