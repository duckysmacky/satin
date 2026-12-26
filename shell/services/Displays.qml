pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config
import "../logic/displays.js" as Logic

// The monitors and how they are set up. A change that could leave the screen black goes back by itself unless it is kept.
Singleton {
    id: root

    property var list: []         // see logic/displays.js, along with { about, modes }
    property var before: null     // the setup to return to while a change waits to be kept
    property int left: 0          // seconds until then

    function look() { read.running = true; }

    function change(name, patch) { apply(Logic.change(list, name, patch), true); }
    function place(name, x, y) { apply(Logic.change(list, name, Logic.snap(list, name, x, y)), false); }
    function apply(next, ask) {
        const old = before ?? list;
        list = next;
        tell(next);
        if (ask) {
            before = old;
            left = 15;
        } else if (!before) save();
    }
    function keep() {
        before = null;
        save();
    }
    function back() {
        list = before;
        before = null;
        tell(list);
    }
    function tell(l) { hypr.exec(["hyprctl", "eval", l.map(Logic.rule).join("; ")]); }
    function save() { file.setText(Logic.file(list)); }

    Component.onCompleted: look()
    Timer { interval: 1000; repeat: true; running: root.before !== null; onTriggered: if (--root.left <= 0) root.back() }
    Connections {
        target: Quickshell
        function onScreensChanged() {
            // The last one was unplugged and the other is switched off: the file knows to switch it on again.
            if (!Quickshell.screens.length) hypr.exec(["hyprctl", "reload"]);
            else again.restart();
            // The question whether to keep it has to be somewhere.
            if (root.before) ask.restart();
        }
    }
    Timer { id: ask; interval: 400; onTriggered: if (root.before && Quickshell.screens.length && !(Ui.open === "settings" && Quickshell.screens.some(s => s.name === Ui.screen))) Ui.show("settings", "", "Monitors") }
    Timer { id: again; interval: 700; onTriggered: root.look() }
    Process {
        id: hypr
        stdout: StdioCollector { onStreamFinished: if (text.trim() !== "ok") console.warn("Hyprland did not take the displays:", text.trim()) }
        onExited: again.restart()
    }
    Process {
        id: read
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let found;
                try { found = JSON.parse(text); } catch (e) { return; }
                root.list = found.map(m => {
                    const modes = m.availableModes.map(Logic.mode).filter(v => v);
                    // One that is off has no size of its own.
                    const now = m.width > 0 && !m.disabled ? { w: m.width, h: m.height, rate: Number(m.refreshRate.toFixed(2)) } : modes[0] ?? { w: 1920, h: 1080, rate: 60 };
                    return {
                        name: m.name, about: m.make || m.model ? (m.make + " " + m.model).trim() : m.description || m.name, modes: modes, w: now.w, h: now.h, rate: now.rate,
                        x: m.x, y: m.y, scale: Logic.nearest(Logic.scales(now.w, now.h), m.scale || 1), transform: m.transform, on: !m.disabled,
                        mirror: m.mirrorOf === "none" ? "" : found.find(o => String(o.id) === String(m.mirrorOf))?.name ?? m.mirrorOf,
                    };
                });
            }
        }
    }
    FileView { id: file; path: Config.state + "/displays.lua"; printErrors: false }
}
