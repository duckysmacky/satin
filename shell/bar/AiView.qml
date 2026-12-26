import QtQuick
import qs.components
import qs.config
import qs.services

// A ring for each account: one inside the other, or side by side with logos and numbers.
Hot {
    id: root

    property var bar
    property string key
    readonly property bool apart: Config.ai.numbers || Config.ai.icons

    label: "AI limits" + Limits.mains.map(m => ", " + m.name + " " + Math.round(Limits.part(m.limit.used) * 100) + "%").join("")
    implicitWidth: !Limits.mains.length ? 0 : apart ? row.implicitWidth + 24 : height
    implicitHeight: 40
    onAct: Ui.toggle("ai", bar.screen.name)

    Item {
        anchors.fill: parent
        visible: !root.apart
        Repeater {
            model: Limits.mains.slice(0, 4)
            Ring {
                required property var modelData
                required property int index
                anchors.centerIn: parent
                width: 26 - 6.4 * index
                height: width
                line: 2.1
                value: Limits.part(modelData.limit.used)
                color: modelData.limit.used > 80 ? Theme.load(modelData.limit.used / 100) : Theme.bar(Theme.dim)
                track: modelData.limit.used > 80 ? Theme.fade(Theme.load(modelData.limit.used / 100), 0.3) : Theme.track
            }
        }
    }
    Row {
        id: row
        visible: root.apart
        x: 12
        height: parent.height
        spacing: Config.ai.numbers ? 12 : 8
        Repeater {
            model: Limits.mains
            Row {
                required property var modelData
                height: parent.height
                spacing: 7
                Ring {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Config.ai.icons ? 26 : 19
                    height: width
                    line: Config.ai.icons ? 2.2 : 3
                    value: Limits.part(parent.modelData.limit.used)
                    color: Theme.load(parent.modelData.limit.used / 100)
                    Logo { anchors.centerIn: parent; visible: Config.ai.icons; maker: parent.parent.modelData.maker; size: 13 }
                }
                Txt { visible: Config.ai.numbers; text: Math.round(Limits.part(parent.modelData.limit.used) * 100) + "%"; strong: true; height: parent.height }
            }
        }
    }
}
