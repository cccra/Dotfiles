import QtQuick
import qs.services
import qs.widgets

// How the desktop looks: gaps, corners, borders, transparency, blur, glass and animations.
// Changes show at once and are kept, on top of the defaults in hyprland.lua and the palette.
Panel {
    id: root

    panelWidth: 340

    PanelHeader {
        title: "UI tweaks"
        backTo: "quick"
        TextBtn {
            height: Theme.buttonSize
            label: "Reset"
            enabled: Tweaks.now.changed
            opacity: enabled ? 1 : 0.35
            onClicked: Tweaks.reset()
        }
    }

    // ── What the parts are made of ──
    component Card: Rectangle {
        default property alias content: lines.data
        width: parent.width
        height: lines.height + 2 * Theme.cardPad
        radius: Theme.radiusInner
        color: Theme.surface
        Column {
            id: lines
            x: Theme.cardPad
            y: Theme.cardPad
            width: parent.width - 2 * Theme.cardPad
            spacing: Theme.gap
        }
    }
    // One of the numbers in Tweaks, by its name there.
    component Tweak: Amount {
        required property string name
        width: parent.width
        value: Tweaks.now[name]
        onMoved: value => Tweaks.set(name, value)
        onHeldChanged: Tweaks.held = held
    }
    // An opacity, shown the other way around: further right lets more through.
    component Transparency: Amount {
        required property string name
        width: parent.width
        to: 0.6
        step: 0.01
        value: 1 - Tweaks.now[name]
        reading: Math.round(value * 100) + "%"
        onMoved: value => Tweaks.set(name, Number((1 - value).toFixed(2)))
    }
    component Switch: Choice {
        required property string name
        width: parent.width
        onCard: true
        options: [{ name: "on", label: "On" }, { name: "off", label: "Off" }]
        current: Tweaks.now[name] ? "on" : "off"
        onChosen: choice => Tweaks.set(name, choice === "on")
    }
    // On top of a card, for as long as what is in it is off.
    component SaverNote: Txt {
        visible: Tweaks.now.saver
        text: "Off in power saver mode"
        font.pixelSize: Theme.fontSmall
        color: Theme.dim
    }

    Card {
        Txt { text: "Windows"; font.bold: true }
        Tweak { title: "Inner gaps"; name: "gaps_in"; to: 20 }
        Tweak { title: "Outer gaps"; name: "gaps_out"; to: 40 }
        Tweak { title: "Corners"; name: "rounding"; to: 24 }
        Tweak { title: "Borders"; name: "border_size"; to: 6 }
    }
    Card {
        Item {
            width: parent.width
            height: heading.height
            Txt { id: heading; text: "Transparency"; font.bold: true }
            Txt {                        // the other theme has its own
                anchors.right: parent.right
                anchors.baseline: heading.baseline
                text: "in " + Theme.name
                font.pixelSize: Theme.fontSmall
                color: Theme.dim
            }
        }
        Transparency { title: "Focused"; name: "active_opacity" }
        Transparency { title: "Unfocused"; name: "inactive_opacity" }
        Transparency { title: "Panels"; name: "panel_opacity" }
        Transparency { title: "Bar"; name: "bar_opacity" }
    }
    Card {
        SaverNote {}
        Switch { title: "Blur"; name: "blur"; usable: !Tweaks.now.saver }
        Tweak { title: "Size"; name: "blur_size"; from: 1; to: 20; usable: Tweaks.now.blur }
        Tweak { title: "Passes"; name: "blur_passes"; from: 1; to: 4; usable: Tweaks.now.blur }
        Switch { title: "Glass"; name: "glass"; usable: Tweaks.now.glass_ready && !Tweaks.now.saver }
    }
    Card {
        SaverNote {}
        Switch { title: "Animations"; name: "animations"; usable: !Tweaks.now.saver }
        Tweak {
            title: "Speed"
            name: "animation_speed"
            from: 0.5
            to: 3
            step: 0.1
            reading: value.toFixed(1) + "×"
            usable: Tweaks.now.animations
        }
    }
}
