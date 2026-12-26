import Quickshell
import QtQuick
import qs.components
import qs.services

FocusScope {
    id: root

    property var screen
    readonly property var item: Stash.shot
    readonly property real part: item ? Math.min(420 / item.w, 300 / item.h, 1) : 1

    implicitWidth: 456
    implicitHeight: 18 + picture.height + 12 + 36 + 18

    Shot {
        id: picture
        y: 18
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(80, (root.item?.w ?? 420) * root.part)
        height: Math.max(60, (root.item?.h ?? 200) * root.part)
        radius: 14
        item: root.item
    }
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 18 }
        spacing: 8
        Btn { height: 36; kind: "primary"; text: "Edit"; icon: "draw"; onAct: { const p = root.item.path; Ui.close(); Quickshell.execDetached(["swappy", "-f", p]); } }
        Btn { height: 36; text: "Copy"; icon: "content_copy"; onAct: { Stash.copy(root.item); Ui.close(); } }
        Btn { height: 36; text: "Open"; icon: "open_in_new"; onAct: { const p = root.item.path; Ui.close(); Apps.url(p); } }
        IconButton { width: 36; height: 36; icon: "delete"; label: "Forget it"; onAct: { const i = root.item; Ui.close(); Stash.remove(i); } }
    }
}
