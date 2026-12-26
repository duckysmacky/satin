pragma Singleton

import Quickshell
import QtQuick
import qs.config

// The one timer there is. Focus is a timer that also keeps notifications quiet.
Singleton {
    id: root

    property int total: 0
    property real left: 0         // seconds
    property real endsAt: 0       // ms
    property bool paused: false
    property bool focus: false
    readonly property bool running: total > 0

    function start(seconds, quiet) {
        total = seconds;
        left = seconds;
        endsAt = Date.now() + seconds * 1000;
        paused = false;
        focus = quiet ?? false;
    }
    function pause() {
        if (paused) endsAt = Date.now() + left * 1000;
        paused = !paused;
    }
    function stop() {
        total = 0;
        focus = false;
    }

    Timer {
        interval: 250; repeat: true
        running: root.running && !root.paused
        onTriggered: {
            root.left = Math.max(0, (root.endsAt - Date.now()) / 1000);
            if (root.left > 0) return;
            const quiet = root.focus;
            root.stop();
            Notes.tell(quiet ? "Focus is over" : "Time is up", quiet ? "Take a break" : "Your timer has ended", quiet ? "self_improvement" : "timer");
            Quickshell.execDetached(["sh", "-c", "pw-play /usr/share/sounds/freedesktop/stereo/complete.oga"]);
        }
    }
}
