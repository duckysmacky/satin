import QtQuick
import qs.components

// A setting that is a line of text, taken over with Enter or on leaving it.
Option {
    id: root

    required property var of
    required property string key
    property string hint

    Field {
        id: field
        width: 260
        hint: root.hint
        text: root.of[root.key]
        function save() { if (root.of[root.key] !== text.trim()) root.of[root.key] = text.trim(); }
        onAccepted: save()
        input.onActiveFocusChanged: if (!input.activeFocus) save()
        Component.onDestruction: save()
    }
}
