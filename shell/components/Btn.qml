import QtQuick
import qs.services

Hot {
    id: root

    property string text
    property string icon
    property string kind: "normal"   // primary, normal, quiet
    readonly property color ink: kind === "primary" ? Theme.onAccent : kind === "quiet" ? Theme.dim : Theme.text

    label: text
    radius: Math.min(height / 2, 14)
    implicitHeight: 32
    implicitWidth: row.implicitWidth + 26

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.kind === "primary" ? Theme.accent : root.kind === "quiet" ? "transparent" : Theme.track
        z: -1
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Icon { visible: root.icon; name: root.icon; size: 16; color: root.ink; height: parent.height }
        Txt { visible: root.text; text: root.text; strong: true; color: root.ink; width: Math.min(implicitWidth, root.width - 16 - (root.icon ? 22 : 0)) }
    }
}
