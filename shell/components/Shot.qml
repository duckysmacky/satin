import QtQuick
import qs.services

// A picture that can be dragged into any program.
Photo {
    id: root

    property var item

    source: item ? "file://" + item.path : ""
    Drag.active: drag.active
    Drag.dragType: Drag.Automatic
    Drag.supportedActions: Qt.CopyAction
    Drag.mimeData: ({ "text/uri-list": "file://" + encodeURI(item?.path ?? "") + "\r\n" })
    Drag.imageSource: source
    Drag.imageSourceSize: Qt.size(160, 0)

    DragHandler { id: drag; target: null }
    Rectangle { anchors.fill: parent; radius: root.radius; color: "transparent"; border { width: 1; color: Theme.line } }
}
