import QtQuick
import qs.services

Rectangle {
    id: root

    property bool on: false

    implicitWidth: 42
    implicitHeight: 24
    radius: 12
    color: on ? Theme.accent : Theme.track
    Behavior on color { ColorAnimation { duration: Motion.time(120) } }

    Rectangle {
        x: root.on ? root.width - 20.5 : 3.5
        anchors.verticalCenter: parent.verticalCenter
        width: 17; height: 17; radius: 8.5
        color: root.on ? Theme.onAccent : Theme.dim
        Behavior on x { enabled: Motion.on; Spring { kind: Motion.panel } }
    }
}
