import QtQuick
import qs.services

Hot {
    id: root

    property string icon
    property real size: 18
    property color color: Theme.dim
    property bool filled: false

    implicitWidth: 32
    implicitHeight: 32

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.size
        color: root.color
        filled: root.filled
        scale: root.pressed ? 0.86 : 1
        Behavior on scale { enabled: Motion.on; Spring { kind: Motion.bounce; epsilon: 0.002 } }
    }
}
