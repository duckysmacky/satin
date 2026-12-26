import QtQuick
import qs.components
import qs.config
import qs.services
import "../logic/color.js" as Color

Page {
    id: root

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
            Field { width: 110; height: 34; hint: "#rrggbb"; text: Config.look.accent; onAccepted: if (!text.trim() || Color.parse(text)) Config.look.accent = text.trim() }
        }
    }
    Line { title: "Font"; sub: "In use: " + Theme.font; of: Config.look; key: "font"; hint: "The best one installed" }

    Section { text: "Glass" }
    Choice { title: "Behind the glass"; sub: ({ live: "Windows and wallpaper, blurred by Hyprland", wallpaper: "Only the wallpaper, costs almost nothing", solid: "Nothing, a plain colour" })[Config.look.glass]; of: Config.look; key: "glass"; choices: [{ key: "live", name: "Live" }, { key: "wallpaper", name: "Wallpaper" }, { key: "solid", name: "Solid" }] }
    Range { title: "Tint"; sub: "Less lets more through"; of: Config.look; key: "tint"; from: 0.3; to: 0.95; enabled: Config.look.glass !== "solid"; opacity: enabled ? 1 : 0.45 }

    Section { text: "Movement" }
    Choice { title: "Animations"; of: Config.look; key: "motion"; choices: [{ key: "springy", name: "Springy" }, { key: "calm", name: "Calm" }, { key: "off", name: "Off" }] }
    Choice { title: "Speed"; of: Config.look; key: "speed"; choices: [{ key: "relaxed", name: "Relaxed" }, { key: "normal", name: "Normal" }, { key: "snappy", name: "Snappy" }] }
    Check { title: "Long titles scroll by"; of: Config.look; key: "marquee" }
    Check { title: "Player in the colours of the album"; of: Config.look; key: "albumColour" }
}
