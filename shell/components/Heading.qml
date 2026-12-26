import QtQuick
import qs.services

// The head of a page or panel, with room for buttons on the right.
Item {
    id: root

    property string title
    property string sub
    property bool back: false
    default property alias buttons: row.data
    signal returned

    implicitHeight: 40

    IconButton { id: arrow; visible: root.back; x: -6; width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter; icon: "arrow_back"; size: 19; label: "Back"; onAct: root.returned() }
    Column {
        x: root.back ? 36 : 2
        width: row.x - x - 8
        anchors.verticalCenter: parent.verticalCenter
        Txt { width: parent.width; text: root.title; size: root.sub ? 16 : 17; strong: true }
        Txt { width: parent.width; visible: root.sub; text: root.sub; size: 12; color: Theme.dim }
    }
    Row { id: row; anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: 6 }
}
