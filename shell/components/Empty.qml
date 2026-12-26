import QtQuick
import qs.services

Column {
    property string icon
    property string title
    property string sub

    spacing: 3
    Icon { anchors.horizontalCenter: parent.horizontalCenter; name: parent.icon; size: 26; color: Theme.faint; height: 32 }
    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: parent.title; strong: true; color: Theme.dim }
    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: parent.sub; size: 12; color: Theme.faint; visible: text }
}
