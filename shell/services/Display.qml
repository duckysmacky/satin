pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Brightness of the laptop's own screen, and night light.
Singleton {
    id: root

    property string device: ""
    property real most: 1
    property real level: 0
    property bool night: false
    readonly property bool available: device !== ""

    signal changed

    function look() { read.running = true; }
    function set(v) {
        level = Math.min(Math.max(v, 0.01), 1);
        write.restart();
    }
    function step(by) {
        set(level + by);
        changed();
    }

    Component.onCompleted: look()

    Process {
        id: read
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.split("\n")[0].split(",");
                if (f.length < 5) return;
                root.device = f[0];
                root.most = Number(f[4]);
                root.level = Number(f[2]) / root.most;
            }
        }
    }
    // Dragging the slider asks for far more changes than the hardware needs.
    Timer {
        id: write
        interval: 30
        onTriggered: apply.exec(["brightnessctl", "-q", "-d", root.device, "set", String(Math.round(root.level * root.most))])
    }
    Process { id: apply }

    Process {
        running: root.night
        command: ["hyprsunset", "-t", String(Config.night.temperature)]
        onExited: root.night = false
    }
}
