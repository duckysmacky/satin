import QtQuick
import qs.components
import qs.config
import qs.services
import "../logic/usage.js" as Usage
import "../logic/words.js" as Words

FocusScope {
    id: root

    property var screen

    function span(w) {
        const time = !w.length ? "" : w.length <= 21600 ? "Session" : w.length <= 86400 ? "Day" : w.length <= 86400 * 8 ? "Week" : "Month";
        return w.label && time ? w.label + ", " + time.toLowerCase() : w.label || time || "Limit";
    }

    implicitWidth: 360
    implicitHeight: column.implicitHeight + 36
    Component.onCompleted: Limits.load()

    Column {
        id: column
        x: 18; y: 18
        width: root.width - 36
        spacing: 16

        Empty { width: parent.width; visible: !Limits.shown.length; icon: "data_usage"; title: "No limits found"; sub: "Use Claude, Codex, Antigravity or Copilot once" }
        Repeater {
            model: Limits.shown
            Column {
                id: account
                required property var modelData
                width: column.width
                spacing: 10
                Item {
                    width: parent.width
                    height: 20
                    Logo { id: logo; visible: Config.ai.panelIcons; maker: account.modelData.maker; size: 18; y: 1; color: account.modelData.maker === "Claude" ? "#d97757" : Theme.text }
                    Txt { x: logo.visible ? 27 : 0; text: account.modelData.name; size: 15; strong: true }
                    Txt { anchors.right: parent.right; text: "seen " + Words.ago(account.modelData.seen * 1000, Limits.now * 1000).replace(/^(\d.*)$/, "$1 ago"); size: 11.5; color: Theme.faint; y: 4 }
                }
                Repeater {
                    model: account.modelData.windows.map(w => Usage.current(w, Limits.now))
                    Item {
                        id: row
                        required property var modelData
                        readonly property real out: Usage.runsOut(modelData, Limits.now)
                        readonly property real gone: Usage.gone(modelData, Limits.now)
                        width: column.width
                        height: 44
                        Txt { text: root.span(row.modelData); size: 12.5; color: Theme.dim }
                        Txt { anchors.right: parent.right; text: Math.round(Limits.part(row.modelData.used) * 100) + (Limits.left ? "% left" : "% used"); size: 12.5; strong: true }
                        Rectangle {
                            y: 21
                            width: parent.width; height: 7; radius: 3.5
                            color: Theme.track
                            Rectangle { width: parent.width * Limits.part(row.modelData.used); height: 7; radius: 3.5; color: Theme.load(row.modelData.used / 100) }
                            // Where an even pace would be by now.
                            Rectangle { visible: row.gone >= 0; x: parent.width * (Limits.left ? 1 - row.gone : row.gone) - 1; y: -2; width: 2; height: 11; radius: 1; color: Theme.dim }
                        }
                        Txt {
                            y: 31
                            width: parent.width
                            size: 11.5
                            color: row.out >= 0 ? Theme.warn : Theme.faint
                            text: row.modelData.used >= 100 && row.modelData.resetsAt > Limits.now ? "Used up, back in " + Words.span(row.modelData.resetsAt - Limits.now) : row.out >= 0 ? "At this pace used up in " + Words.span(row.out) : row.modelData.resetsAt > Limits.now ? "Resets in " + Words.span(row.modelData.resetsAt - Limits.now) : "Not used since the last reset"
                        }
                    }
                }
            }
        }
    }
}
