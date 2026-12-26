import QtQuick
import qs.services

// The sound of the music, as five bars.
Row {
    id: root

    property color color: Media.tint

    spacing: 2.6
    height: 20
    Repeater {
        model: 5
        Rectangle {
            required property int index
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            radius: 1.5
            height: 3 + 17 * Media.bars[index]
            color: root.color
            Behavior on height { NumberAnimation { duration: 60 } }
        }
    }
}
