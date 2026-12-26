import QtQuick
import qs.components
import qs.config
import qs.services
import "../logic/layout.js" as Layout

Page {
    id: root

    readonly property var islands: ({ workspaces: ["Workspaces", "view_carousel"], status: ["Weather, status and clock", "schedule"], pill: ["Pill", "pill"], apps: ["Start and apps", "apps"], disk: ["Disk", "hard_drive"], memory: ["Memory", "memory_alt"], cpu: ["Processor", "memory"], ai: ["AI limits", "data_usage"], github: ["GitHub", "data_object"], tray: ["Tray", "more_horiz"] })
    readonly property var order: Config.bar.order
    readonly property var hidden: Object.keys(islands).filter(k => !order.includes(k))

    Choice { title: "Edge of the screen"; of: Config.bar; key: "edge"; choices: [{ key: "bottom", name: "Bottom" }, { key: "top", name: "Top" }] }
    Check { title: "On every screen"; of: Config.bar; key: "everyScreen" }
    Check { title: "Hide by itself"; sub: "Comes back at the edge of the screen"; of: Config.bar; key: "autoHide" }
    Check { title: "Keep windows off the bar"; of: Config.bar; key: "reserve" }
    Check { title: "Panels beside the bar"; sub: "Instead of growing out of it"; of: Config.bar; key: "floating" }

    Section { text: "Apps" }
    Range { title: "Icon size"; of: Config.bar; key: "iconSize"; from: 18; to: 30; step: 1; unit: " px" }
    Check { title: "Icons grow under the pointer"; of: Config.bar; key: "magnify" }
    Check { title: "Live pictures of the windows"; of: Config.bar; key: "previews" }
    Check { title: "Only the windows of the same screen"; of: Config.bar; key: "ownApps" }
    Check { title: "Middle click closes"; sub: "Otherwise it opens another window"; of: Config.bar; key: "middleCloses" }

    Section { text: "Islands, from left to right" }
    Repeater {
        model: [...root.order.filter(k => root.islands[k]), ...root.hidden]
        Card {
            id: row
            required property string modelData
            readonly property int at: root.order.indexOf(modelData)
            readonly property bool fixed: modelData === "pill" || modelData === "apps"
            width: root.width
            height: 46
            radius: 14
            Icon { x: 14; width: 20; height: parent.height; name: root.islands[row.modelData][1]; size: 18; color: row.at < 0 ? Theme.faint : Theme.dim }
            Txt { x: 46; height: parent.height; text: root.islands[row.modelData][0]; color: row.at < 0 ? Theme.faint : Theme.text }
            Row {
                anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                spacing: 4
                IconButton { visible: row.at > 0; icon: "arrow_upward"; size: 17; label: "Further left"; onAct: Config.bar.order = Layout.move(root.order, row.at, row.at - 1) }
                IconButton { visible: row.at >= 0 && row.at < root.order.length - 1; icon: "arrow_downward"; size: 17; label: "Further right"; onAct: Config.bar.order = Layout.move(root.order, row.at, row.at + 1) }
                Hot { visible: !row.fixed; anchors.verticalCenter: parent.verticalCenter; width: 42; height: 24; label: root.islands[row.modelData][0]; onAct: Config.bar.order = Config.toggled(root.order, row.modelData); Toggle { on: row.at >= 0 } }
            }
        }
    }
}
