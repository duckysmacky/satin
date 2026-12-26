pragma Singleton

import Quickshell
import QtQuick
import qs.config

// Every spring and duration of the shell comes from here. A spring is an angular frequency and a damping ratio.
Singleton {
    readonly property bool on: Config.look.motion !== "off"
    readonly property bool springy: Config.look.motion === "springy"
    readonly property real pace: ({ relaxed: 0.72, snappy: 1.4 })[Config.look.speed] ?? 1

    readonly property var panel: [15, 0.78]
    // Shrinking never overshoots: a bounce on the way out reads as a glitch.
    readonly property var retreat: [19, 1]
    readonly property var follow: [22, 0.82]
    readonly property var bounce: [25, 0.42]
    readonly property var feedback: [32, 1]

    function time(ms) { return on ? Math.round(ms / pace) : 0; }
}
