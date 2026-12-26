import QtQuick
import qs.components
import qs.services
import "../logic/words.js" as Words

// Processor, memory or disks, and which programs use them.
FocusScope {
    id: root

    property var screen
    property string kind: "cpu"

    implicitWidth: 340
    implicitHeight: column.implicitHeight + 36
    Component.onCompleted: { kind = Ui.open; if (kind !== "disk") Stats.watched = kind; }
    Component.onDestruction: Stats.watched = ""

    component Bar: Rectangle {
        property real value: 0
        height: 7
        radius: 3.5
        color: Theme.track
        Rectangle { width: Math.max(7, parent.width * Math.min(1, parent.value)); height: 7; radius: 3.5; color: Theme.load(parent.value); Behavior on width { enabled: Motion.on; Spring {} } }
    }

    Column {
        id: column
        x: 18; y: 18
        width: root.width - 36
        spacing: 14

        Item {
            width: parent.width
            height: 40
            Txt { text: ({ cpu: "Processor", memory: "Memory", disk: "Disks" })[root.kind]; size: 15; strong: true; height: parent.height }
            Txt { anchors.right: parent.right; visible: root.kind !== "disk"; text: Math.round((root.kind === "cpu" ? Stats.cpu : Stats.memory) * 100) + "%"; size: 26; strong: true; height: parent.height }
        }
        Chart { visible: root.kind === "cpu"; width: parent.width; height: 72; line: 2; values: Stats.history; color: Theme.load(Stats.cpu) }
        Column {
            visible: root.kind === "memory"
            width: parent.width
            spacing: 7
            Bar { width: parent.width; value: Stats.memory }
            Txt { text: Words.bytes(Stats.memoryUsed) + " of " + Words.bytes(Stats.memoryTotal); size: 12.5; color: Theme.dim }
            Bar { visible: Stats.swapTotal > 0; width: parent.width; value: Stats.swapUsed / Math.max(1, Stats.swapTotal) }
            Txt { visible: Stats.swapTotal > 0; text: "Swap, " + Words.bytes(Stats.swapUsed) + " of " + Words.bytes(Stats.swapTotal); size: 12.5; color: Theme.dim }
        }
        Repeater {
            model: root.kind === "disk" ? Stats.disks : []
            Hot {
                id: disk
                required property var modelData
                width: column.width
                height: 54
                radius: 12
                label: modelData.mount
                onAct: { Ui.close(); Apps.url(modelData.mount); }
                Txt { x: 8; y: 6; width: parent.width / 2; text: disk.modelData.mount === "/" ? "System" : disk.modelData.mount; strong: true }
                Txt { anchors { right: parent.right; rightMargin: 8 } y: 6; text: Words.bytes(disk.modelData.free) + " free of " + Words.bytes(disk.modelData.total); size: 12.5; color: Theme.dim }
                Bar { x: 8; y: 33; width: parent.width - 16; value: disk.modelData.used / disk.modelData.total }
            }
        }
        Column {
            visible: root.kind !== "disk"
            width: parent.width
            Repeater {
                model: Stats.top.length ? Stats.top : Array(6).fill({ name: "", value: 0 })
                Item {
                    id: row
                    required property var modelData
                    width: column.width
                    height: 28
                    Txt { width: parent.width - 80; height: parent.height; text: row.modelData.name }
                    Txt { anchors.right: parent.right; height: parent.height; visible: row.modelData.name; text: root.kind === "cpu" ? (row.modelData.value * 100).toFixed(1) + "%" : Words.bytes(row.modelData.value); size: 12.5; color: Theme.dim }
                }
            }
        }
    }
}
