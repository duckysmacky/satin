import QtQuick
import qs.components
import qs.config
import qs.services
import "../logic/color.js" as Color

Page {
    id: root

    property bool picking: false

    Choice { title: "Theme"; of: Config.look; key: "theme"; choices: [{ key: "dark", name: "Dark" }, { key: "light", name: "Light" }] }
    Option {
        title: "Accent"
        sub: Config.look.accent ? Config.look.accent : "From the wallpaper"
        wide: true
        Row {
            spacing: 8
            Repeater {
                model: ["", "#8b7cff", "#5b9dff", "#35c2c9", "#4ccb7f", "#f2b84b", "#ff8a5c", "#ff6b8b", "#d77bf0"]
                Hot {
                    id: dot
                    required property string modelData
                    readonly property bool on: Config.look.accent === modelData
                    width: 34; height: 34
                    label: modelData || "From the wallpaper"
                    onAct: Config.look.accent = modelData
                    Rectangle { anchors { fill: parent; margins: dot.on ? 5 : 3 } radius: width / 2; color: dot.modelData || Theme.found }
                    Rectangle { anchors.fill: parent; radius: 17; color: "transparent"; visible: dot.on; border { width: 2; color: Theme.text } }
                    Icon { anchors.centerIn: parent; visible: !dot.modelData; name: "wallpaper"; size: 15; color: Color.contrast(Theme.found, Qt.color("white")) > 3 ? "white" : "#101014" }
                }
            }
            Field { width: 100; height: 34; hint: "#rrggbb"; text: Config.look.accent; onAccepted: if (!text.trim() || Color.parse(text)) Config.look.accent = text.trim() }
            IconButton { width: 34; height: 34; icon: "palette"; filled: root.picking; color: root.picking ? Theme.accent : Theme.dim; label: "Pick a colour"; onAct: root.picking = !root.picking }
        }
    }
    Card {
        visible: root.picking
        width: root.width
        height: 208
        radius: 14
        Shade { x: 16; y: 16; width: parent.width - 32 - 134; value: Theme.wanted; onPicked: c => Config.look.accent = String(c) }
        Column {
            anchors { right: parent.right; rightMargin: 16; top: parent.top; topMargin: 16 }
            spacing: 8
            Rectangle { width: 118; height: 62; radius: 12; color: Theme.accent; Txt { anchors.centerIn: parent; text: String(Theme.wanted); strong: true; color: Theme.onAccent } }
            Btn {
                width: 118
                icon: "colorize"
                text: "From screen"
                onAct: {
                    const on = Ui.screen;
                    Search.pickColour(c => { if (c) Config.look.accent = c; Ui.show("settings", on, "Look"); });
                }
            }
            Btn { width: 118; icon: "wallpaper"; text: "Wallpaper"; onAct: Config.look.accent = "" }
        }
    }
    Check { title: "Icons on the bar in the accent"; sub: "Apps, tray and AI limits instead of their own colours"; of: Config.look; key: "tintIcons" }
    Line { title: "Font"; sub: "In use: " + Theme.font; of: Config.look; key: "font"; hint: "The best one installed" }

    Section { text: "Glass" }
    Choice { title: "Behind the glass"; sub: ({ live: "Windows and wallpaper, blurred by Hyprland", wallpaper: "Only the wallpaper, costs almost nothing", solid: "Nothing, a plain colour" })[Config.look.glass]; of: Config.look; key: "glass"; choices: [{ key: "live", name: "Live" }, { key: "wallpaper", name: "Wallpaper" }, { key: "solid", name: "Solid" }] }
    Range { title: "Tint"; sub: "Less lets more through"; of: Config.look; key: "tint"; from: 0.3; to: 0.95; enabled: Config.look.glass !== "solid"; opacity: enabled ? 1 : 0.45 }

    Section { text: "Windows" }
    Check { title: "See-through windows"; sub: "All of them, with the blur chosen under Blur; full screen ones stay solid"; of: Config.look; key: "seeThrough" }
    Range { title: "Opacity"; of: Config.look; key: "windows"; from: 0.3; to: 1; enabled: Config.look.seeThrough; opacity: enabled ? 1 : 0.45 }

    Section { text: "Movement" }
    Choice { title: "Animations"; of: Config.look; key: "motion"; choices: [{ key: "springy", name: "Springy" }, { key: "calm", name: "Calm" }, { key: "off", name: "Off" }] }
    Choice { title: "Speed"; of: Config.look; key: "speed"; choices: [{ key: "relaxed", name: "Relaxed" }, { key: "normal", name: "Normal" }, { key: "snappy", name: "Snappy" }] }
    Check { title: "Long titles scroll by"; of: Config.look; key: "marquee" }
    Check { title: "Player in the colours of the album"; of: Config.look; key: "albumColour" }
}
