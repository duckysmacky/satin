import QtQuick
import Quickshell.Widgets
import qs.services

// An app's icon, or the first letter of its name when the theme has none.
Item {
    id: root

    property string source
    property string name
    property real size: 24

    implicitWidth: size
    implicitHeight: size

    IconImage { id: image; anchors.fill: parent; source: root.source; visible: root.source; mipmap: true; asynchronous: true }
    Rectangle {
        anchors.fill: parent
        visible: !root.source
        radius: height * 0.26
        color: Theme.track
        Txt { anchors.centerIn: parent; text: (root.name[0] ?? "?").toUpperCase(); size: root.size * 0.5; strong: true; color: Theme.dim }
    }
}
