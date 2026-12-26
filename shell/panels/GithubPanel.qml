import QtQuick
import qs.components
import qs.services

FocusScope {
    id: root

    property var screen
    readonly property int weeks: 26
    // Whole weeks, so that every column starts on the same day.
    readonly property var days: Github.last((weeks - 1) * 7 + Clock.now.getDay() + 1)

    implicitWidth: 436
    implicitHeight: 208

    Txt { x: 18; y: 18; text: Github.user; size: 15; strong: true }
    Txt { x: 18; y: 40; text: Github.today + " today, " + Github.year + " in a year"; size: 12.5; color: Theme.dim }
    IconButton { anchors { right: parent.right; rightMargin: 14 } y: 16; width: 34; height: 34; icon: "open_in_new"; label: "Open the profile"; onAct: { Ui.close(); Apps.url("https://github.com/" + Github.user); } }
    Grid {
        x: 18; y: 74
        rows: 7
        flow: Grid.TopToBottom
        spacing: 3.4
        Repeater {
            model: root.days
            Rectangle {
                required property var modelData
                width: 12; height: 12; radius: 3.4
                color: modelData.level ? Theme.fade(Theme.accent, [0.35, 0.55, 0.78, 1][modelData.level - 1]) : Theme.track
            }
        }
    }
}
