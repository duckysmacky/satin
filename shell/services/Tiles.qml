pragma Singleton

import Quickshell
import QtQuick
import qs.config

// What the small tiles of the quick settings can be: { name, icon, on, act }.
Singleton {
    readonly property var all: ({
        quiet: { name: "Quiet", icon: "notifications_off", on: Config.alerts.quiet, act: () => Config.alerts.quiet = !Config.alerts.quiet },
        focus: { name: "Focus", icon: "target", on: Timers.focus, act: () => Timers.focus ? Timers.stop() : Timers.start(Config.panel.focusMinutes * 60, true) },
        night: { name: "Night light", icon: "nightlight", on: Display.night, act: () => Display.night = !Display.night },
        dark: { name: "Dark", icon: "dark_mode", on: Theme.dark, act: () => Config.look.theme = Theme.dark ? "light" : "dark" },
        shot: { name: "Screenshot", icon: "screenshot_region", on: false, act: () => Search.shoot("area") },
        record: { name: "Record", icon: "videocam", on: false, act: () => { Ui.close(); Quickshell.execDetached([Config.scripts + "/record.sh"]); } },
        colour: { name: "Colour", icon: "colorize", on: false, act: () => Search.pickColour() },
        mute: { name: "Mute", icon: Audio.muted ? "volume_off" : "volume_up", on: Audio.muted, act: () => Audio.mute() },
        game: { name: "Game mode", icon: "sports_esports", on: Game.on, act: () => Game.toggle() },
        windows: { name: "See-through", icon: "opacity", on: Config.look.seeThrough, act: () => Config.look.seeThrough = !Config.look.seeThrough },
        bar: { name: "Hide bar", icon: "dock_to_bottom", on: Config.bar.autoHide, act: () => Config.bar.autoHide = !Config.bar.autoHide },
        power: { name: Power.mode?.name ?? "Power mode", icon: Power.mode?.icon ?? "speed", on: false, act: () => Ui.page = "power" },
    })
}
