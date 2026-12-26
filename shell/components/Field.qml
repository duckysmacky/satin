import QtQuick
import qs.services

Rectangle {
    id: root

    property alias text: input.text
    property alias input: input
    property string hint
    property string icon
    property bool secret: false
    property real size: 13
    signal accepted

    implicitHeight: 36
    radius: Math.min(height / 2, 14)
    color: input.activeFocus ? Theme.raised : Theme.well

    Icon {
        id: glyph
        visible: root.icon
        x: 12
        width: 20
        height: root.height
        name: root.icon
        size: root.size + 5
        color: Theme.dim
    }
    TextInput {
        id: input
        anchors { fill: parent; leftMargin: root.icon ? 40 : 14; rightMargin: 12 }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.text
        selectionColor: Theme.fade(Theme.accent, 0.35)
        selectedTextColor: Theme.text
        font { family: Theme.font; pixelSize: root.size }
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        activeFocusOnTab: true
        selectByMouse: true
        renderType: Text.NativeRendering
        Accessible.name: root.hint
        onAccepted: root.accepted()

        Txt { anchors.fill: parent; visible: !input.text; text: root.hint; size: root.size; color: Theme.faint }
        cursorDelegate: Rectangle {
            width: 1.6
            color: Theme.accent
            visible: input.activeFocus
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: input.activeFocus
                PauseAnimation { duration: 550 }
                PropertyAction { value: 0 }
                PauseAnimation { duration: 450 }
                PropertyAction { value: 1 }
            }
        }
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; cursorShape: Qt.IBeamCursor }
}
