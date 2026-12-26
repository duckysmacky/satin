import QtQuick
import qs.components
import qs.services

Column {
    id: root

    spacing: 10

    Heading {
        width: parent.width
        back: true
        title: "Power"
        sub: Power.battery ? Power.percent + "%" + (Power.left ? ", " + Power.left + (Power.plugged ? " to full" : " left") : Power.plugged ? ", plugged in" : "") : ""
        onReturned: Ui.page = ""
    }
    Repeater {
        model: Power.modes
        Hot {
            id: row
            required property var modelData
            readonly property bool on: modelData.key === Power.mode?.key
            width: root.width
            height: 48
            radius: 14
            label: modelData.name
            Accessible.role: Accessible.RadioButton
            onAct: Power.use(modelData)
            Rectangle { anchors.fill: parent; radius: 14; z: -1; color: row.on ? Theme.accent : Theme.card }
            Icon { x: 14; width: 22; height: parent.height; name: row.modelData.icon; size: 20; color: row.on ? Theme.onAccent : Theme.text }
            Txt { x: 48; height: parent.height; text: row.modelData.name; strong: true; color: row.on ? Theme.onAccent : Theme.text }
        }
    }
    Grid {
        columns: 5
        spacing: 6
        Repeater {
            model: Power.actions
            Hot {
                id: cell
                required property var modelData
                width: (root.width - 24) / 5
                height: 60
                radius: 14
                label: modelData.name
                onAct: { Ui.close(); Power.run(modelData.name); }
                Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 11; name: cell.modelData.icon; size: 20 }
                Txt { x: 2; width: parent.width - 4; y: 37; horizontalAlignment: Text.AlignHCenter; text: cell.modelData.name; size: 11.5; color: Theme.dim }
            }
        }
    }
}
