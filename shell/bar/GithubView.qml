import QtQuick
import qs.components
import qs.services

Hot {
    property var bar
    property string key

    label: "GitHub, " + Github.today + " today"
    implicitWidth: Object.keys(Github.days).length ? row.implicitWidth + 24 : 0
    onAct: Ui.toggle("github", bar.screen.name)

    Row {
        id: row
        x: 10
        height: parent.height
        spacing: 6
        Icon { name: "data_object"; size: 17; color: Theme.bar(Theme.dim); height: parent.height }
        Txt { text: Github.today; strong: true; height: parent.height }
        Txt { text: "today"; size: 12.5; color: Theme.dim; height: parent.height; rightPadding: 3 }
        Row {
            spacing: 3
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: Github.last(7)
                Rectangle { required property var modelData; width: 10; height: 10; radius: 3; color: modelData.level ? Theme.fade(Theme.accent, [0.35, 0.55, 0.78, 1][modelData.level - 1]) : Theme.track }
            }
        }
    }
}
