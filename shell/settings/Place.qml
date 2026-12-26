import QtQuick
import qs.components
import qs.services

// A line of a list whose order can be changed and whose parts can be left out.
Card {
    id: root

    property string icon
    property string title
    property bool on: true
    property bool fixed: false      // cannot be left out
    property bool first: false
    property bool last: false
    default property alias extra: more.data
    signal moved(int by)
    signal toggled

    width: parent?.width ?? 0
    height: 46
    radius: 14
    Icon { x: 14; width: 20; height: parent.height; name: root.icon; size: 18; color: root.on ? Theme.dim : Theme.faint }
    Txt { x: 46; height: parent.height; text: root.title; color: root.on ? Theme.text : Theme.faint }
    Row {
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        spacing: 4
        Row { id: more; anchors.verticalCenter: parent.verticalCenter; rightPadding: 6 }
        IconButton { visible: root.on; enabled: !root.first; opacity: enabled ? 1 : 0.3; icon: "arrow_upward"; size: 17; label: root.title + " further to the front"; onAct: root.moved(-1) }
        IconButton { visible: root.on; enabled: !root.last; opacity: enabled ? 1 : 0.3; icon: "arrow_downward"; size: 17; label: root.title + " further to the back"; onAct: root.moved(1) }
        Hot { opacity: root.fixed ? 0 : 1; enabled: !root.fixed; anchors.verticalCenter: parent.verticalCenter; width: 42; height: 24; label: root.title; onAct: root.toggled(); Toggle { on: root.on } }
    }
}
