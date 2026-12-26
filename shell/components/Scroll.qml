import QtQuick
import qs.services

// The same for content that is not a list.
Flickable {
    id: root

    default property alias content: inner.data

    clip: true
    contentWidth: width
    contentHeight: inner.childrenRect.height
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height

    // Keeps what has the keyboard in view.
    function reveal(item) {
        if (!item) return;
        const y = item.mapToItem(inner, 0, 0).y;
        if (y < contentY || y + item.height > contentY + height) contentY = Math.max(0, Math.min(y - height / 3, contentHeight - height));
    }

    Item { id: inner; width: root.width; height: childrenRect.height }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const by = event.pixelDelta.y || event.angleDelta.y * 0.6;
            root.contentY = Math.max(0, Math.min(root.contentY - by, Math.max(0, root.contentHeight - root.height)));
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
        y: root.contentY / Math.max(1, root.contentHeight - root.height) * (root.height - height)
    }
}
