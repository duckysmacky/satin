pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Hyprland does the blurring and makes windows see-through; this tells it how. The same text goes to a file the Hyprland profile loads at start.
Singleton {
    id: root

    readonly property var variants: ["kawase", "frost", "acrylic", "haze", "aurora", "drops", "heat_shimmer", "ripple", "water"]
    // [key, label, from, to, default]
    readonly property var options: ({
        acrylic: [["aberration", "Aberration", 0, 0.5, 0.04], ["bulb", "Bulb", 0, 200, 48], ["clarity", "Clarity", 0, 1, 0.82], ["refraction", "Refraction", 0, 100, 24]],
        aurora: [["speed", "Speed", 0, 10, 1], ["intensity", "Intensity", 0, 1, 0.35]],
        drops: [["speed", "Speed", 0, 10, 3]],
        haze: [["intensity", "Intensity", 0, 1, 0.35], ["iridescence", "Iridescence", 0, 1, 0.7]],
        heat_shimmer: [["speed", "Speed", 0, 10, 1]],
        ripple: [["strength", "Strength", 0, 32, 30], ["radius", "Radius", 1, 1000, 400], ["width", "Wave width", 1, 200, 32], ["duration", "Duration", 0.05, 5, 0.45]],
        water: [["strength", "Strength", 0, 32, 32], ["radius", "Radius", 1, 1000, 20], ["speed", "Speed", 0, 10, 0.76], ["damping", "Damping", 0, 1, 0.95], ["duration", "Duration", 0.5, 60, 12]],
    })
    readonly property bool live: Config.look.glass === "live"

    function option(variant, spec) { return Config.blur.options[variant + "." + spec[0]] ?? spec[4]; }
    function setOption(variant, key, value) { Config.blur.options = Object.assign({}, Config.blur.options, { [variant + "." + key]: value }); }

    readonly property string lua: {
        const b = Config.blur, n = v => String(Number(v.toFixed(4)));
        const variant = variants.includes(b.variant) ? b.variant : "kawase";
        const own = (options[variant] ?? []).map(s => `${s[0]} = ${n(option(variant, s))}`).join(", ");
        const windows = Config.look.seeThrough ? n(Config.look.windows) : 1;
        return `hl.config({ decoration = { active_opacity = ${windows}, inactive_opacity = ${windows}, fullscreen_opacity = 1, blur = { enabled = true, size = ${b.size}, passes = ${b.passes}, noise = ${n(b.noise)}, `
            + `contrast = ${n(b.contrast)}, brightness = ${n(b.brightness)}, vibrancy = ${n(b.vibrancy)}, variant = "${variant}"`
            + (own ? `, ${variant} = { ${own} }` : "") + " } } })";
    }

    readonly property bool ready: Config.ready
    onReadyChanged: if (ready) apply.restart()
    onLuaChanged: if (ready) apply.restart()

    Timer {
        id: apply
        interval: 150
        onTriggered: {
            file.setText("-- Written by Satin (Settings > Blur, Appearance).\n" + root.lua + "\n");
            if (!Game.on) tell.exec(["hyprctl", "eval", root.lua]);
        }
    }
    Process {
        id: tell
        stdout: StdioCollector { onStreamFinished: if (text.trim() !== "ok") console.warn("Hyprland did not take the blur:", text.trim()) }
    }
    FileView {
        id: file
        path: Config.state + "/look.lua"
        printErrors: false
    }
}
