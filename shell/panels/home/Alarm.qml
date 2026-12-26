import QtQuick
import qs.components
import qs.config
import qs.services
import "../../logic/words.js" as Words

// Starts a timer or a stretch of focus, and shows the one that runs.
Card {
    id: root

    height: 52

    Row {
        x: 8
        height: parent.height
        spacing: 6
        visible: !Timers.running
        Field {
            id: field
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 16 - presets.width - 6
            icon: "timer"
            hint: "Timer, like 12 or 1h 30m"
            onAccepted: {
                const s = Words.duration(text);
                if (s) { Timers.start(s); text = ""; }
            }
        }
        Row {
            id: presets
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Btn { text: "5"; label: "5 minutes"; implicitWidth: 38; height: 36; onAct: Timers.start(300) }
            Btn { text: "15"; label: "15 minutes"; implicitWidth: 38; height: 36; onAct: Timers.start(900) }
            Btn { text: "Focus"; icon: "target"; height: 36; onAct: Timers.start(Config.panel.focusMinutes * 60, true) }
        }
    }
    Item {
        anchors.fill: parent
        visible: Timers.running
        Ring { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 28; height: 28; line: 3; value: Timers.left / Math.max(1, Timers.total) }
        Txt { x: 52; height: parent.height; text: Words.countdown(Math.ceil(Timers.left)); size: 18; strong: true }
        Txt { x: 128; height: parent.height; text: Timers.paused ? "Paused" : Timers.focus ? "Focus, all quiet" : "Timer"; color: Theme.dim }
        Row {
            anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            spacing: 4
            IconButton { width: 34; height: 34; icon: Timers.paused ? "play_arrow" : "pause"; filled: true; label: Timers.paused ? "Resume" : "Pause"; onAct: Timers.pause() }
            IconButton { width: 34; height: 34; icon: "close"; label: "Stop"; onAct: Timers.stop() }
        }
    }
}
