import QtQuick
import qs.components
import qs.config
import qs.services as S

Page {
    id: root

    Component.onCompleted: { S.Wallpaper.look(); S.Wallpaper.list(); }

    Line { title: "Folder"; of: Config.wallpaper; key: "folder"; hint: "~/Pictures/Wallpapers" }
    Note { visible: !S.Wallpaper.found.length; text: "No pictures in " + S.Wallpaper.folder }
    Connections { target: S.Wallpaper; function onFolderChanged() { S.Wallpaper.list(); } }
    Grid {
        columns: 3
        spacing: 8
        Repeater {
            model: S.Wallpaper.found
            Hot {
                id: tile
                required property string modelData
                width: (root.width - 16) / 3
                height: width * 0.6
                radius: 14
                label: modelData.split("/").pop()
                onAct: S.Wallpaper.pick(modelData)
                Photo { anchors.fill: parent; radius: 14; source: "file://" + tile.modelData; z: -1 }
                Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; visible: S.Wallpaper.path === tile.modelData; border { width: 3; color: S.Theme.accent } }
            }
        }
    }
}
