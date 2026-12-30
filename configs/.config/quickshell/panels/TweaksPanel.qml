import QtQuick
import qs.services
import qs.widgets

// How the desktop looks: gaps, corners, borders, shadows, transparency, blur, glass and animations.
// Changes show at once and are kept, on top of the defaults in hyprland.lua.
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
    // The title of a card, with a note at the end of the line.
    component Heading: Item {
        property alias title: heading.text
        property alias note: aside.text
        width: parent.width
        height: heading.height
        Txt { id: heading; font.bold: true }
        Txt {
            id: aside
            anchors.right: parent.right
            anchors.baseline: heading.baseline
            font.pixelSize: Theme.fontSmall
            color: Theme.dim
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
    // One for the edges of the glass, there only while that is on.
    component Lens: Tweak {
        visible: Tweaks.now.glass && Tweaks.now.glass_ready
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
    readonly property string saverNote: Tweaks.now.saver ? "off in power saver mode" : ""

    // The cards scroll on a screen that is too low for all of them.
    Flickable {
        id: cards
        width: parent.width
        height: Math.min(contentHeight, Math.max(240, root.screenHeight - y - 110))
        contentHeight: column.implicitHeight
        onContentHeightChanged: contentY = Math.max(0, Math.min(contentY, contentHeight - height))
        clip: contentHeight > height
        interactive: false           // by the wheel or touchpad only: dragging is for the sliders
        SmoothScroll { view: cards }

        Column {
            id: column
            width: parent.width
            spacing: root.spacing
            Card {
                Heading { title: "Windows" }
                Tweak { title: "Inner gaps"; name: "gaps_in"; to: 20 }
                Tweak { title: "Outer gaps"; name: "gaps_out"; to: 40 }
                Tweak { title: "Corners"; name: "rounding"; to: 24 }
                Tweak { title: "Borders"; name: "border_size"; to: 6 }
            }
            Card {
                Heading { title: "Drop shadow" }
                Switch { title: "Shadow"; name: "shadow" }
                Tweak { title: "Size"; name: "shadow_size"; from: 2; to: 80; step: 2; usable: Tweaks.now.shadow }
                Tweak { title: "Strength"; name: "shadow_strength"; from: 0.05; to: 1; step: 0.05; reading: Math.round(value * 100) + "%"; usable: Tweaks.now.shadow }
                Tweak { title: "Drop"; name: "shadow_drop"; to: 40; usable: Tweaks.now.shadow }
            }
            Card {
                Heading { title: "Transparency" }
                Transparency { title: "Focused"; name: "active_opacity" }
                Transparency { title: "Unfocused"; name: "inactive_opacity" }
                Transparency { title: "Panels"; name: "panel_opacity" }
                Transparency { title: "Bar"; name: "bar_opacity" }
                // How much further light goes than the numbers above, to look the same as dark.
                Tweak { title: "Light boost"; name: "light_match"; from: 1; to: 2.5; step: 0.1; reading: value.toFixed(1) + "×" }
                Switch { title: "Solid text"; name: "solid_text"; usable: Tweaks.now.solid_ready }
                Tweak {
                    title: "Contrast"
                    name: "text_contrast"
                    to: 7
                    step: 0.5
                    reading: value > 0 ? value.toFixed(1) : "off"
                    usable: Tweaks.now.glass && Tweaks.now.glass_ready
                }
            }
            Card {
                Heading { title: "Blur and glass"; note: root.saverNote }
                Switch { title: "Blur"; name: "blur"; usable: !Tweaks.now.saver }
                Tweak { title: "Size"; name: "blur_size"; from: 1; to: 20; usable: Tweaks.now.blur }
                Tweak { title: "Passes"; name: "blur_passes"; from: 1; to: 4; usable: Tweaks.now.blur }
                Switch { title: "Glass"; name: "glass"; usable: Tweaks.now.glass_ready && !Tweaks.now.saver }
                Lens { title: "Bending"; name: "lens_bend"; to: 6; step: 0.25; reading: Math.round(value * 100) + "%" }
                Lens { title: "Edge width"; name: "lens_reach"; from: 4; to: 90; reading: Math.round(value) + "%" }
                Lens { title: "Rainbow"; name: "lens_rainbow"; to: 1; step: 0.05; reading: Math.round(value * 100) + "%" }
                Lens { title: "Top light"; name: "shine_top"; to: 1; step: 0.05; reading: value > 0 ? Math.round(value * 100) + "%" : "off" }
                Lens { title: "Glow"; name: "shine_glow"; to: 1; step: 0.05; reading: value > 0 ? Math.round(value * 100) + "%" : "off" }
                Lens { title: "Bright rim"; name: "shine_rim"; to: 1; step: 0.05; reading: value > 0 ? Math.round(value * 100) + "%" : "off" }
            }
            Card {
                Heading { title: "Animations"; note: root.saverNote }
                Switch { title: "Motion"; name: "animations"; usable: !Tweaks.now.saver }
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
    }
}
