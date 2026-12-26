import QtQuick
import QtQuick.Effects
import qs.services

// The logo of an AI maker in one colour, or its first letter when there is none.
Item {
    id: root

    property string maker
    property real size: 16
    property color color: Theme.bar(({ Claude: "#d97757" })[maker] ?? Theme.text)
    readonly property bool known: ["Claude", "Codex", "Copilot", "Antigravity", "OpenCode", "Cursor", "Grok", "Gemini"].includes(maker)

    implicitWidth: size
    implicitHeight: size

    Image {
        anchors.fill: parent
        visible: root.known
        source: root.known ? Qt.resolvedUrl("../icons/" + root.maker.toLowerCase() + ".svg") : ""
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        layer.enabled: visible
        layer.effect: MultiEffect { colorization: 1; colorizationColor: root.color }
    }
    Txt { anchors.centerIn: parent; visible: !root.known; text: root.maker[0] ?? "?"; size: root.size * 0.8; strong: true; color: root.color }
}
