import QtQuick
import qs.services

// Something to click: lights up under the pointer and from the point of the click, works from the keyboard,
// and has a name for screen readers.
MouseArea {
    id: root

    property real radius: height / 2
    property bool glows: true
    property string label
    signal act

    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: act()
    Keys.onReturnPressed: act()
    Keys.onSpacePressed: act()

    onPressed: mouse => {
        light.at = Qt.vector2d(mouse.x, mouse.y);
        if (Motion.on && glows) bloom.restart();
    }
    onClicked: mouse => { if (mouse.button === Qt.LeftButton) act(); }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.glow
        opacity: root.glows && root.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.time(90) } }
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border { width: 2; color: Theme.accent }
        visible: root.activeFocus
    }
    ShaderEffect {
        id: light

        property vector2d at
        property real progress: 1
        readonly property real pad: 0
        readonly property real radius: root.radius
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property color color: Theme.ink(0.22)

        anchors.fill: parent
        visible: bloom.running
        fragmentShader: Qt.resolvedUrl("../shaders/bloom.frag.qsb")
        NumberAnimation on progress { id: bloom; running: false; from: 0; to: 1; duration: Motion.time(420) }
    }
}
