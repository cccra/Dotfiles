import QtQuick
import qs.services
import qs.widgets

SwitchBar {
    options: [{ name: "light", label: "󰖙  Light" }, { name: "dark", label: "󰖔  Dark" }]
    current: Theme.name
    onChosen: name => Theme.set(name)
}
