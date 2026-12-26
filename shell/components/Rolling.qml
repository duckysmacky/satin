import QtQuick
import qs.config
import qs.services

// Text that scrolls by when it is too long for its place.
Item {
    id: root

    property string text
    property real size: 13
    property bool strong: true
    property color color: Theme.text
    readonly property real natural: one.implicitWidth
    readonly property bool rolls: natural > width + 1 && Config.look.marquee && Motion.on

    clip: true
    onTextChanged: if (rolls) Qt.callLater(rolling.restart)
    implicitHeight: one.implicitHeight

    Txt { id: one; x: root.rolls ? -strip.shift : 0; text: root.text; size: root.size; strong: root.strong; color: root.color; width: root.rolls ? implicitWidth : root.width }
    Txt { visible: root.rolls; x: one.x + one.width + 36; text: root.text; size: root.size; strong: root.strong; color: root.color }
    QtObject { id: strip; property real shift: 0 }
    SequentialAnimation {
        id: rolling
        running: root.rolls && root.visible
        loops: 2
        onRunningChanged: strip.shift = 0
        PauseAnimation { duration: 2500 }
        NumberAnimation { target: strip; property: "shift"; from: 0; to: one.implicitWidth + 36; duration: (one.implicitWidth + 36) * 28 }
        PropertyAction { target: strip; property: "shift"; value: 0 }
    }
}
