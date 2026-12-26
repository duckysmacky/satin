import QtQuick
import qs.components
import qs.config
import qs.services

// A ring for each account, one inside the other, quiet until a limit is nearly used up.
Hot {
    id: root

    property var bar
    property string key

    label: "AI limits" + Limits.mains.map(m => ", " + m.name + " " + Math.round(Limits.part(m.limit.used) * 100) + "%").join("")
    implicitWidth: !Limits.mains.length ? 0 : Config.ai.numbers ? row.implicitWidth + 24 : height
    implicitHeight: 40
    onAct: Ui.toggle("ai", bar.screen.name)

    Item {
        anchors.fill: parent
        visible: !Config.ai.numbers
        Repeater {
            model: Limits.mains.slice(0, 3)
            Ring {
                required property var modelData
                required property int index
                anchors.centerIn: parent
                width: 24 - 7.4 * index
                height: width
                line: 2.3
                value: Limits.part(modelData.limit.used)
                color: modelData.limit.used > 80 ? Theme.load(modelData.limit.used / 100) : Theme.dim
                track: modelData.limit.used > 80 ? Theme.fade(Theme.load(modelData.limit.used / 100), 0.3) : Theme.track
            }
        }
    }
    Row {
        id: row
        visible: Config.ai.numbers
        x: 10
        height: parent.height
        spacing: 12
        Repeater {
            model: Limits.mains.slice(0, 3)
            Row {
                required property var modelData
                height: parent.height
                spacing: 7
                Ring { anchors.verticalCenter: parent.verticalCenter; width: 19; height: 19; line: 3; value: Limits.part(modelData.limit.used); color: Theme.load(modelData.limit.used / 100) }
                Txt { text: Math.round(Limits.part(modelData.limit.used) * 100) + "%"; strong: true; height: parent.height }
            }
        }
    }
}
