import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    id: root

    property date shown: Clock.now
    property string day: Clock.today
    readonly property int shift: (new Date(shown.getFullYear(), shown.getMonth(), 1).getDay() - (Config.general.mondayFirst ? 1 : 0) + 7) % 7
    readonly property int weeks: Math.ceil((shift + new Date(shown.getFullYear(), shown.getMonth() + 1, 0).getDate()) / 7)
    readonly property var events: Agenda.on(day)

    function turn(by) { shown = new Date(shown.getFullYear(), shown.getMonth() + by, 1); }

    Item {
        width: parent.width
        height: 34
        Txt { x: 4; height: parent.height; text: Qt.formatDate(root.shown, "MMMM yyyy"); size: 14; strong: true }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            Btn { visible: root.shown.getMonth() !== Clock.now.getMonth() || root.shown.getFullYear() !== Clock.now.getFullYear(); text: "Today"; kind: "quiet"; implicitHeight: 30; onAct: { root.shown = Clock.now; root.day = Clock.today; } }
            IconButton { icon: "chevron_left"; label: "Previous month"; onAct: root.turn(-1) }
            IconButton { icon: "chevron_right"; label: "Next month"; onAct: root.turn(1) }
        }
    }
    Row {
        Repeater {
            model: 7
            Txt { required property int index; width: root.width / 7; height: 22; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDate(new Date(2024, 0, index + (Config.general.mondayFirst ? 1 : 7)), "ddd").slice(0, 2); size: 11.5; color: Theme.faint }
        }
    }
    Grid {
        columns: 7
        WheelHandler { onWheel: event => root.turn(event.angleDelta.y > 0 ? -1 : 1) }
        Repeater {
            model: root.weeks * 7
            Hot {
                id: cell
                required property int index
                readonly property date date: new Date(root.shown.getFullYear(), root.shown.getMonth(), index - root.shift + 1)
                readonly property string key: Qt.formatDate(date, "yyyy-MM-dd")
                readonly property bool today: key === Clock.today
                readonly property bool chosen: key === root.day
                width: root.width / 7
                height: 34
                glows: false
                label: Qt.formatDate(date, "d MMMM")
                onAct: root.day = key
                Rectangle {
                    anchors.centerIn: parent
                    width: 32; height: 32; radius: 16
                    color: cell.today ? Theme.accent : cell.chosen ? Theme.raised : cell.containsMouse ? Theme.glow : "transparent"
                }
                Txt {
                    anchors.centerIn: parent
                    text: cell.date.getDate()
                    size: 12.5
                    strong: cell.today || cell.chosen
                    color: cell.today ? Theme.onAccent : cell.date.getMonth() === root.shown.getMonth() ? Theme.text : Theme.faint
                }
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 26; width: 4; height: 4; radius: 2; visible: Agenda.events.some(e => e.day === cell.key); color: cell.today ? Theme.onAccent : Theme.accent }
            }
        }
    }
    Item { width: 1; height: 8 }
    Repeater {
        model: root.events
        Hot {
            id: row
            required property var modelData
            width: root.width
            height: 36
            radius: 11
            label: modelData.title
            Rectangle { x: 8; y: 9; width: 3; height: 18; radius: 1.5; color: Theme.accent }
            Txt { x: 20; height: parent.height; width: 60; text: row.modelData.minutes < 0 ? "All day" : Clock.minutes(row.modelData.minutes); size: 12.5; color: Theme.dim }
            Txt { x: 80; height: parent.height; width: parent.width - 120; text: row.modelData.title }
            IconButton { anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } width: 28; height: 28; icon: "close"; size: 15; visible: row.containsMouse || containsMouse || activeFocus; label: "Remove"; onAct: Agenda.remove(row.modelData) }
        }
    }
    Field {
        width: parent.width
        icon: "event"
        hint: root.day === Clock.today ? "Add, like \"Dentist tomorrow 3pm\"" : "Add on " + Qt.formatDate(new Date(root.day + "T12:00"), "d MMMM")
        onAccepted: if (Agenda.add(text, root.day)) text = ""
    }
}
