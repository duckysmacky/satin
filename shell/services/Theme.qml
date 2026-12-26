pragma Singleton

import Quickshell
import QtQuick
import qs.config
import "../logic/color.js" as Color

// Colours and type. The glass takes its hue from the accent, the accent comes from the wallpaper.
Singleton {
    id: root

    readonly property bool dark: Config.look.theme !== "light"
    readonly property color found: Color.accent(quantizer.colors) ?? "#8b7cff"
    readonly property color wanted: Color.parse(Config.look.accent) ?? found

    readonly property color accent: readable(wanted)
    readonly property color onAccent: on(accent)

    readonly property color text: dark ? "#f6f6f8" : "#16161a"
    readonly property color dim: ink(dark ? 0.66 : 0.62)
    readonly property color faint: ink(dark ? 0.42 : 0.44)
    readonly property color card: dark ? ink(0.065) : Qt.rgba(1, 1, 1, 0.46)
    readonly property color track: ink(dark ? 0.12 : 0.08)
    readonly property color well: ink(dark ? 0.065 : 0.055)
    readonly property color raised: dark ? ink(0.17) : Qt.rgba(1, 1, 1, 0.88)
    readonly property color glow: ink(dark ? 0.065 : 0.045)
    readonly property color line: ink(dark ? 0.09 : 0.08)
    readonly property color rim: Qt.rgba(1, 1, 1, dark ? 0.16 : 0.7)
    readonly property color good: dark ? "#4ade80" : "#16a34a"
    readonly property color warn: dark ? "#fbbf24" : "#b45309"
    readonly property color bad: dark ? "#f87171" : "#dc2626"

    // Game mode switches off the blur that live glass needs.
    readonly property string glass: Game.on ? "solid" : Config.look.glass
    readonly property real hue: Color.hsl(accent).h
    // White glass needs more body than black, or a dark wallpaper makes it look dirty.
    readonly property real strength: glass === "solid" ? 1 : dark ? Config.look.tint : 1 - (1 - Config.look.tint) * 0.45
    readonly property color tintTop: dark ? Qt.hsla(hue, 0.16, 0.075, strength) : Qt.hsla(hue, 0.30, 0.97, strength)
    readonly property color tintBottom: dark ? Qt.hsla(hue, 0.20, 0.055, Math.min(1, strength + 0.08)) : Qt.hsla(hue, 0.32, 0.928, Math.min(1, strength + 0.06))

    readonly property var families: Qt.fontFamilies()
    readonly property string font: {
        const wish = [Config.look.font, "Segoe UI Variable Static Text", "Inter", "Rubik", "Noto Sans"];
        return wish.find(f => f && families.includes(f)) ?? Qt.application.font.family;
    }
    // Static builds of Segoe UI Variable have a family of their own for each weight.
    readonly property string bold: families.includes(font + " Semibold") ? font + " Semibold" : font
    readonly property string icons: "Material Symbols Rounded"

    function ink(alpha) { return dark ? Qt.rgba(1, 1, 1, alpha) : Qt.rgba(0, 0, 0, alpha); }
    // On light glass an accent also has to hold against white.
    function readable(c) {
        if (!dark) while (Color.contrast(c, Qt.color("white")) < 4.5) c = Color.mix(c, Qt.color("black"), 0.06);
        return c;
    }
    function on(c) {
        return !dark || Color.contrast(c, Qt.color("#101014")) < Color.contrast(c, Qt.color("white")) ? "white" : "#101014";
    }
    // For icons on the bar.
    function bar(c) { return Config.look.tintIcons ? accent : c; }
    function fade(c, alpha) { return Qt.rgba(c.r, c.g, c.b, alpha); }
    // Green while there is room would only be noise, so a load is the accent until it is high.
    function load(v) { return v > 0.92 ? bad : v > 0.8 ? warn : accent; }

    ColorQuantizer {
        id: quantizer
        source: Wallpaper.path ? "file://" + Wallpaper.path : ""
        depth: 5
        rescaleSize: 64
    }
}
