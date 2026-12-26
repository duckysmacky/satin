import Quickshell.Services.SystemTray
import QtQuick
import qs.components
import qs.services

Item {
    id: root

    property var bar
    property string key

    implicitWidth: SystemTray.items.values.length ? row.implicitWidth + 10 : 0
    Row {
        id: row
        x: 5
        height: parent.height
        Repeater {
            model: SystemTray.items
            TrayButton {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                item: modelData
                tinted: true
                onAsked: Ui.popupTray(modelData, root.bar.screen.name, mapToItem(null, width / 2, 0).x, root.bar.menuY)
            }
        }
    }
}
