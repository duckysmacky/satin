import QtQuick
import qs.components

// A setting with a few values: choices is [{ key, name }].
Option {
    id: root

    required property var of
    required property string key
    property var choices: []
    property real room: Math.min(340, choices.length * 104)

    Segments { width: root.room; items: root.choices; current: root.of[root.key]; onPicked: key => root.of[root.key] = key }
}
