import QtQuick
import qs.services

// Picks a colour: how strong and how bright in the field, which one on the strip below.
Item {
    id: root

    property color value
    signal picked(color value)

    property real hue: 0
    property real strength: 0
    property real light: 1
    readonly property color own: Qt.hsva(hue, strength, light, 1)

    implicitHeight: 176
    onValueChanged: take()
    Component.onCompleted: take()

    function take() {
        if (Qt.colorEqual(value, String(own))) return;
        // Greys have no hue; the strip stays where it was.
        if (value.hsvHue >= 0) hue = value.hsvHue;
        strength = value.hsvSaturation;
        light = value.hsvValue;
    }
    function set(h, s, v) {
        const cut = n => Math.min(1, Math.max(0, n));
        hue = Math.min(cut(h), 0.9999);
        strength = cut(s);
        light = cut(v);
        picked(own);
    }

    component Knob: Rectangle {
        width: 18; height: 18; radius: 9
        border { width: 3; color: "white" }
        Rectangle { anchors { fill: parent; margins: -1 } radius: width / 2; color: "transparent"; border { width: 1; color: Qt.rgba(0, 0, 0, 0.35) } }
        Rectangle { anchors { fill: parent; margins: -4 } radius: width / 2; color: "transparent"; border { width: 2; color: Theme.text } visible: parent.parent.activeFocus }
    }

    Rectangle {
        id: field
        width: parent.width
        height: parent.height - 32
        radius: 12
        color: Qt.hsva(root.hue, 1, 1, 1)
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: "Saturation and brightness"
        Keys.onLeftPressed: root.set(root.hue, root.strength - 0.02, root.light)
        Keys.onRightPressed: root.set(root.hue, root.strength + 0.02, root.light)
        Keys.onUpPressed: root.set(root.hue, root.strength, root.light + 0.02)
        Keys.onDownPressed: root.set(root.hue, root.strength, root.light - 0.02)
        Rectangle { anchors.fill: parent; radius: 12; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "white" } GradientStop { position: 1; color: "#00ffffff" } } }
        Rectangle { anchors.fill: parent; radius: 12; gradient: Gradient { GradientStop { position: 0; color: "#00000000" } GradientStop { position: 1; color: "black" } } }
        Knob { x: root.strength * parent.width - 9; y: (1 - root.light) * parent.height - 9; color: root.own }
        MouseArea {
            anchors.fill: parent
            preventStealing: true
            function to(mouse) { root.set(root.hue, mouse.x / width, 1 - mouse.y / height); }
            onPressed: mouse => to(mouse)
            onPositionChanged: mouse => to(mouse)
        }
    }
    Rectangle {
        id: strip
        y: parent.height - height
        width: parent.width
        height: 18
        radius: 9
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: "Hue"
        Keys.onLeftPressed: root.set(root.hue - 0.01, root.strength, root.light)
        Keys.onRightPressed: root.set(root.hue + 0.01, root.strength, root.light)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#ff0000" }
            GradientStop { position: 0.1667; color: "#ffff00" }
            GradientStop { position: 0.3333; color: "#00ff00" }
            GradientStop { position: 0.5; color: "#00ffff" }
            GradientStop { position: 0.6667; color: "#0000ff" }
            GradientStop { position: 0.8333; color: "#ff00ff" }
            GradientStop { position: 1; color: "#ff0000" }
        }
        Knob { x: root.hue * (parent.width - 18); color: Qt.hsva(root.hue, 1, 1, 1) }
        MouseArea {
            anchors.fill: parent
            preventStealing: true
            function to(mouse) { root.set((mouse.x - 9) / (width - 18), root.strength, root.light); }
            onPressed: mouse => to(mouse)
            onPositionChanged: mouse => to(mouse)
        }
    }
}
