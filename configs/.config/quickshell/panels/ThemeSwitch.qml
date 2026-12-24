import QtQuick
import qs.services
import qs.widgets

// Light or dark, for this shell and everything else that the `theme` command colours.
SwitchBar {
    options: [
        { name: "light", label: "󰖙  Light" },
        { name: "dark", label: "󰖔  Dark" }
    ]
    current: Theme.name
    onChosen: name => Theme.set(name)
}
