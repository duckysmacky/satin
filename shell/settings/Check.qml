import QtQuick
import qs.components
import qs.services

// A setting that is on or off.
Option {
    id: root

    required property var of
    required property string key
    readonly property bool on: of[key]

    Toggle { on: root.on }
    Hot {
        parent: root
        anchors.fill: parent
        radius: 14
        label: root.title
        Accessible.role: Accessible.CheckBox
        Accessible.checked: root.on
        onAct: root.of[root.key] = !root.on
    }
}
