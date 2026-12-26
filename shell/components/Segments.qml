import QtQuick
import qs.services

Rectangle {
    id: root

    property var items: []        // [{ key, name }]
    property var current
    signal picked(var key)

    readonly property int at: items.findIndex(i => i.key === current)
    readonly property real cell: (width - 6 - 3 * (items.length - 1)) / Math.max(1, items.length)

    implicitHeight: 36
    radius: 12
    color: Theme.well

    Rectangle {
        visible: root.at >= 0
        x: 3 + root.at * (root.cell + 3)
        y: 3
        width: root.cell
        height: root.height - 6
        radius: 9.5
        color: Theme.raised
        Behavior on x { enabled: Motion.on; Spring {} }
    }
    Repeater {
        model: root.items
        Hot {
            required property var modelData
            required property int index
            readonly property bool on: index === root.at
            x: 3 + index * (root.cell + 3)
            y: 3
            width: root.cell
            height: root.height - 6
            radius: 9.5
            label: modelData.name
            Accessible.role: Accessible.RadioButton
            onAct: root.picked(modelData.key)
            Txt {
                anchors.centerIn: parent
                width: Math.min(implicitWidth, parent.width - 6)
                text: modelData.name
                size: 12.5
                strong: parent.on
                color: parent.on ? Theme.text : Theme.dim
            }
        }
    }
}
