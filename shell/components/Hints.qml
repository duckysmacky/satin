import QtQuick
import qs.services

// Which keys do what.
Row {
    id: root

    property var keys: []

    spacing: 14
    Repeater {
        model: root.keys
        Row {
            required property var modelData
            spacing: 6
            Rectangle {
                width: name.implicitWidth + 12; height: 20; radius: 6
                color: Theme.track
                Txt { id: name; anchors.centerIn: parent; text: parent.parent.modelData[0]; size: 11; color: Theme.dim }
            }
            Txt { height: 20; text: parent.modelData[1]; size: 11.5; color: Theme.faint }
        }
    }
}
