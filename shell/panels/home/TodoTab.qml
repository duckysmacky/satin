import QtQuick
import qs.components
import qs.services

Item {
    id: root

    Field {
        id: field
        width: parent.width
        icon: "add"
        hint: "Something to do"
        onAccepted: { Agenda.addTodo(text); text = ""; }
        Component.onCompleted: input.forceActiveFocus()
    }
    Empty { anchors { centerIn: parent; verticalCenterOffset: 20 } visible: !Agenda.todos.length; icon: "check_circle"; title: "All done" }
    List {
        anchors { fill: parent; topMargin: 42 }
        model: Agenda.todos
        delegate: Hot {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width - 6
            height: 36
            radius: 11
            label: modelData.text
            Accessible.role: Accessible.CheckBox
            onAct: Agenda.tick(index)
            Icon { x: 10; width: 20; height: parent.height; name: row.modelData.done ? "check_circle" : "circle"; filled: row.modelData.done; size: 19; color: row.modelData.done ? Theme.accent : Theme.faint }
            Txt { x: 40; width: parent.width - 80; height: parent.height; text: row.modelData.text; color: row.modelData.done ? Theme.faint : Theme.text; font.strikeout: row.modelData.done }
            IconButton { anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } width: 28; height: 28; icon: "close"; size: 15; visible: row.containsMouse || containsMouse || activeFocus; label: "Remove"; onAct: Agenda.removeTodo(row.index) }
        }
    }
}
