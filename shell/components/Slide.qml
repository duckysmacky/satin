import QtQuick
import qs.services

// A thick slider with its icon inside.
Item {
    id: root

    property real value: 0
    property string icon
    property string label
    signal moved(real value)

    implicitHeight: 38
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: label
    Keys.onLeftPressed: moved(Math.max(0, value - 0.05))
    Keys.onRightPressed: moved(Math.min(1, value + 0.05))

    Rectangle { anchors.fill: parent; radius: height / 2; color: Theme.track }
    Rectangle {
        width: root.height + (root.width - root.height) * Math.min(1, Math.max(0, root.value))
        height: root.height
        radius: height / 2
        color: Theme.accent
        Behavior on width { enabled: Motion.on && !area.pressed; Spring { kind: Motion.feedback } }
    }
    Icon { visible: root.icon; name: root.icon; size: Math.min(root.height * 0.48, 18); color: Theme.onAccent; width: root.height; height: root.height }
    Rectangle { anchors.fill: parent; radius: height / 2; color: "transparent"; border { width: 2; color: Theme.text } visible: root.activeFocus }

    MouseArea {
        id: area
        anchors.fill: parent
        function to(x) { root.moved(Math.min(1, Math.max(0, (x - root.height / 2) / (root.width - root.height)))); }
        onPressed: mouse => to(mouse.x)
        onPositionChanged: mouse => to(mouse.x)
        onWheel: wheel => root.moved(Math.min(1, Math.max(0, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
