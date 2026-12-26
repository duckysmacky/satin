import QtQuick
import qs.components
import qs.services
import "../logic/words.js" as Words

// Memory, processor or disk.
Hot {
    id: root

    property var bar
    property string key

    readonly property var disk: Stats.disks.find(d => d.mount === "/home") ?? Stats.disks[0] ?? { total: 1, used: 0, free: 0 }
    readonly property real value: key === "cpu" ? Stats.cpu : key === "memory" ? Stats.memory : disk.used / disk.total

    label: ({ cpu: "Processor", memory: "Memory", disk: "Disks" })[key] + ", " + Math.round(value * 100) + "%"
    implicitWidth: row.implicitWidth + 24
    onAct: Ui.toggle(key, bar.screen.name)

    Row {
        id: row
        x: 10
        height: parent.height
        spacing: 8

        Icon { visible: root.key === "cpu"; name: "memory"; size: 18; color: Theme.bar(Theme.dim); height: parent.height }
        Ring {
            visible: root.key !== "cpu"
            anchors.verticalCenter: parent.verticalCenter
            value: root.value
            color: Theme.load(root.value)
            Icon { anchors.centerIn: parent; name: root.key === "disk" ? "hard_drive" : "memory_alt"; size: 13; color: Theme.bar(Theme.dim) }
        }
        Txt {
            id: percent
            visible: root.key !== "disk"
            text: Math.round(root.value * 100) + "%"
            strong: true
            height: parent.height
            // The space of the widest number, so that the island does not twitch.
            width: wide.width
            TextMetrics { id: wide; text: "100%"; font: percent.font }
        }
        Txt { visible: root.key === "disk"; text: Words.bytes(root.disk.free); strong: true; height: parent.height }
        Txt { visible: root.key !== "cpu"; text: root.key === "disk" ? "free" : Words.bytes(Stats.memoryUsed); size: 12.5; color: Theme.dim; height: parent.height }
        Chart { visible: root.key === "cpu"; anchors.verticalCenter: parent.verticalCenter; width: 52; height: 18; values: Stats.history; color: Theme.load(root.value) }
    }
}
