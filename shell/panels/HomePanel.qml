import QtQuick
import qs.components
import qs.config
import qs.services
import "home"

FocusScope {
    id: root

    property var screen
    readonly property real pad: 18
    readonly property var tabs: [
        ...(Config.panel.notifications ? [{ key: "notes", name: Notes.items.length ? "Notifications  " + Notes.items.length : "Notifications" }] : []),
        ...(Config.panel.stash ? [{ key: "stash", name: "Stash" }] : []),
        ...(Config.panel.todo ? [{ key: "todo", name: Agenda.undone ? "To-do  " + Agenda.undone : "To-do" }] : []),
    ]
    readonly property string tab: tabs.some(t => t.key === Ui.page) ? Ui.page : tabs[0]?.key ?? ""

    implicitWidth: 456
    implicitHeight: column.implicitHeight + 2 * pad

    Scroll {
        anchors { fill: parent; leftMargin: root.pad; rightMargin: root.pad; topMargin: root.pad; bottomMargin: root.pad }

        Column {
            id: column
            width: parent.width
            spacing: 12

            Heading {
                width: parent.width
                title: Clock.greeting
                sub: Qt.formatDate(Clock.now, "dddd, d MMMM") + (Weather.ready ? "  " + Weather.degrees(Weather.now.temp) + " " + Weather.words(Weather.now.sky).toLowerCase() : "")
                IconButton { width: 34; height: 34; icon: Notes.quiet ? "notifications_off" : "notifications"; color: Notes.quiet ? Theme.accent : Theme.dim; label: "Quiet"; onAct: Config.alerts.quiet = !Config.alerts.quiet }
                IconButton { width: 34; height: 34; icon: "settings"; label: "Settings"; onAct: Ui.show("settings", root.screen.name) }
            }
            Player { width: parent.width; visible: Config.panel.media && Media.player !== null }
            Alarm { width: parent.width; visible: Config.panel.timer }
            Segments { width: parent.width; visible: root.tabs.length > 1; items: root.tabs; current: root.tab; onPicked: key => Ui.page = key }
            Loader {
                width: parent.width
                height: 186
                visible: root.tabs.length > 0
                source: root.tab ? ({ notes: "home/NotesTab.qml", stash: "home/StashTab.qml", todo: "home/TodoTab.qml" })[root.tab] : ""
            }
            Month { width: parent.width; visible: Config.panel.calendar }
        }
    }
}
