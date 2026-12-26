import QtQuick
import qs.services

// A list that only scrolls when it has to, with a thin bar to show where it is.
ListView {
    id: root

    clip: true
    spacing: 2
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    pixelAligned: true
    highlightMoveDuration: 0

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const by = event.pixelDelta.y || event.angleDelta.y * 0.6;
            root.contentY = Math.max(root.originY, Math.min(root.contentY - by, root.originY + Math.max(0, root.contentHeight - root.height)));
        }
    }
    Rectangle {
        parent: root
        anchors { right: parent.right; rightMargin: 1 }
        width: 3
        radius: 1.5
        color: Theme.ink(0.22)
        visible: root.contentHeight > root.height + 1
        height: Math.max(24, root.height * root.height / Math.max(1, root.contentHeight))
        y: (root.contentY - root.originY) / Math.max(1, root.contentHeight - root.height) * (root.height - height)
        z: 2
    }
}
