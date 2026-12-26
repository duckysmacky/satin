import QtQuick
import qs.components
import qs.services

// One line of the settings: what it is on the left, the control on the right.
Card {
    id: root

    property string title
    property string sub
    property real indent: 0         // room for a picture in front
    property bool wide: false       // the control goes below the text
    default property alias control: slot.data
    readonly property alias slot: slot

    width: parent?.width ?? 0
    radius: 14
    height: wide ? 46 + (sub ? 16 : 0) + slot.childrenRect.height + 14 : sub ? 62 : 50

    Column {
        x: 16 + root.indent
        y: root.wide ? 13 : (root.height - height) / 2
        width: root.width - 32 - root.indent - (root.wide ? 0 : slot.width + 16)
        spacing: 1
        Txt { width: parent.width; text: root.title }
        Txt { width: parent.width; visible: text; text: root.sub; size: 12; color: Theme.dim }
    }
    Item {
        id: slot
        x: root.wide ? 16 : root.width - width - 16
        y: root.wide ? root.height - height - 14 : (root.height - height) / 2
        width: root.wide ? root.width - 32 : childrenRect.width
        height: childrenRect.height
    }
}
