import QtQuick
import qs.config
import qs.services
import "../logic/layout.js" as Layout

Page {
    id: root

    readonly property var tiles: Config.quick.tiles.filter(k => Tiles.all[k])

    Check { title: "Wi-Fi"; of: Config.quick; key: "wifi" }
    Check { title: "Bluetooth"; of: Config.quick; key: "bluetooth" }
    Check { title: "Volume"; of: Config.quick; key: "volume" }
    Check { title: "Brightness"; of: Config.quick; key: "brightness" }
    Check { title: "Tray"; sub: "Programs that run in the background"; of: Config.quick; key: "tray" }
    Check { title: "Battery"; of: Config.quick; key: "battery" }

    Section { text: "Tiles, four in a row" }
    Repeater {
        model: [...root.tiles, ...Object.keys(Tiles.all).filter(k => !root.tiles.includes(k))]
        Place {
            required property string modelData
            readonly property int at: root.tiles.indexOf(modelData)
            icon: Tiles.all[modelData].icon
            title: modelData === "power" ? "Power mode" : Tiles.all[modelData].name
            on: at >= 0
            first: at === 0
            last: at === root.tiles.length - 1
            onMoved: by => Config.quick.tiles = Layout.move(root.tiles, at, at + by)
            onToggled: Config.quick.tiles = Config.toggled(root.tiles, modelData)
        }
    }
}
