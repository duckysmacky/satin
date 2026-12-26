import QtQuick
import Quickshell.Widgets
import qs.services

// A picture with round corners, filling its place.
ClippingRectangle {
    id: root

    property alias source: image.source
    property alias status: image.status
    property int mode: Image.PreserveAspectCrop

    color: Theme.track
    Image {
        id: image
        anchors.fill: parent
        fillMode: root.mode
        sourceSize: Qt.size(Math.ceil(root.width * 1.5), 0)
        asynchronous: true
        smooth: true
    }
}
