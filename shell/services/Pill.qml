pragma Singleton

import Quickshell
import QtQuick
import qs.config

// What the pill says at rest: the most urgent thing there is.
Singleton {
    id: root

    property string flash: ""     // "volume" or "brightness", for a moment
    property bool hovered: false
    readonly property string kind: Notes.toast && !(flash && Notes.toast.stays) ? "toast"
        : flash || (Notes.code ? "code"
        : Stash.shot ? "shot"
        : Timers.running ? "timer"
        : Media.playing || Media.player && linger.running ? "media"
        : Agenda.next ? "next" : "idle")

    function blink(what) {
        // The panel has a slider for it.
        if (Ui.open === "quick") return;
        flash = what;
        fade.restart();
    }

    Timer { id: fade; interval: 1500; onTriggered: root.flash = "" }
    // Paused music stays for a while, so that it can go on.
    Timer { id: linger; interval: 120000 }
    Connections { target: Media; function onPlayingChanged() { if (!Media.playing) linger.restart(); } }
    Connections { target: Audio; function onChanged() { root.blink("volume"); } }
    Connections { target: Display; function onChanged() { root.blink("brightness"); } }
}
