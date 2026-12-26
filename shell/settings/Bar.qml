import QtQuick
import qs.components
import qs.config
import qs.services
import "../logic/layout.js" as Layout

Page {
    id: root

    readonly property var islands: ({ workspaces: ["Workspaces", "view_carousel"], status: ["Weather, status and clock", "schedule"], pill: ["Pill", "pill"], apps: ["Start and apps", "apps"], disk: ["Disk", "hard_drive"], memory: ["Memory", "memory_alt"], cpu: ["Processor", "memory"], ai: ["AI limits", "data_usage"], github: ["GitHub", "data_object"], tray: ["Tray", "more_horiz"] })
    readonly property var order: Config.bar.order
    function side(key) { return !order.includes(key) ? "hidden" : Config.bar.sides[key] ?? "center"; }
    // Past the next one on the same side.
    function shift(key, by) {
        const own = order.filter(k => islands[k] && side(k) === side(key));
        const other = own[own.indexOf(key) + by];
        Config.bar.order = Layout.move(order, order.indexOf(key), order.indexOf(other));
    }

    Choice { title: "Edge of the screen"; of: Config.bar; key: "edge"; choices: [{ key: "bottom", name: "Bottom" }, { key: "top", name: "Top" }] }
    Check { title: "On every screen"; of: Config.bar; key: "everyScreen" }
    Check { title: "Hide by itself"; sub: "Comes back at the edge of the screen"; of: Config.bar; key: "autoHide" }
    Check { title: "Keep windows off the bar"; of: Config.bar; key: "reserve" }
    Check { title: "Panels beside the bar"; sub: "Instead of growing out of it"; of: Config.bar; key: "floating" }

    Section { text: "Apps" }
    Check { title: "Show apps"; sub: "Otherwise only the Start button stays"; of: Config.bar; key: "apps" }
    Range { title: "Icon size"; of: Config.bar; key: "iconSize"; from: 18; to: 30; step: 1; unit: " px" }
    Check { title: "Icons grow under the pointer"; of: Config.bar; key: "magnify" }
    Check { title: "Live pictures of the windows"; of: Config.bar; key: "previews" }
    Check { title: "Only the windows of the same screen"; of: Config.bar; key: "ownApps" }
    Check { title: "Middle click closes"; sub: "Otherwise it opens another window"; of: Config.bar; key: "middleCloses" }

    Note { topPadding: 10; text: "Islands can also be dragged on the bar itself, from one side to another." }
    Repeater {
        model: [["left", "Left"], ["center", "Centre"], ["right", "Right"], ["hidden", "Hidden"]]
        Column {
            id: group
            required property var modelData
            readonly property var own: [...root.order, ...Object.keys(root.islands).filter(k => !root.order.includes(k))].filter(k => root.islands[k] && root.side(k) === modelData[0])
            visible: own.length > 0
            width: root.width
            spacing: 6
            Section { text: group.modelData[1] }
            Repeater {
                model: group.own
                Place {
                    id: row
                    required property string modelData
                    required property int index
                    icon: root.islands[modelData][1]
                    title: root.islands[modelData][0]
                    on: group.modelData[0] !== "hidden"
                    fixed: modelData === "pill" || modelData === "apps"
                    first: index === 0
                    last: index === group.own.length - 1
                    onMoved: by => root.shift(modelData, by)
                    onToggled: Config.bar.order = Config.toggled(root.order, modelData)
                    Segments {
                        visible: row.on
                        width: 186; height: 32
                        items: [{ key: "left", name: "Left" }, { key: "center", name: "Centre" }, { key: "right", name: "Right" }]
                        current: root.side(row.modelData)
                        onPicked: key => Config.bar.sides = Object.assign({}, Config.bar.sides, { [row.modelData]: key })
                    }
                }
            }
        }
    }
}
