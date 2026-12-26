import Quickshell.Hyprland
import QtQuick
import qs.components
import qs.services

// The workspaces of this screen: the current one is a long drop, those with windows are brighter.
Item {
    id: root

    property var bar
    property string key

    readonly property var monitor: bar ? Hyprland.monitorFor(bar.screen) : null
    readonly property var spaces: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === monitor).sort((a, b) => a.id - b.id)

    function go(id) { Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = ${JSON.stringify(id)} })` : `workspace ${id}`); }

    implicitWidth: row.implicitWidth + 20

    WheelHandler { onWheel: event => root.go(event.angleDelta.y > 0 ? "m-1" : "m+1") }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2
        Repeater {
            model: root.spaces
            Hot {
                id: space
                required property var modelData
                readonly property bool on: modelData.active
                readonly property bool full: modelData.toplevels.values.length > 0
                width: dot.width + 10
                height: 28
                label: "Workspace " + modelData.name
                onAct: root.go(modelData.id)
                Behavior on width { enabled: Motion.on; Spring { kind: Motion.follow } }
                Rectangle {
                    id: dot
                    anchors.centerIn: parent
                    width: space.on ? 24 : 9
                    height: 9
                    radius: 4.5
                    color: space.modelData.urgent ? Theme.warn : space.on ? Theme.accent : space.full ? Theme.dim : Theme.ink(0.24)
                    Behavior on width { enabled: Motion.on; Spring { kind: Motion.panel } }
                    Behavior on color { ColorAnimation { duration: Motion.time(120) } }
                }
            }
        }
    }
}
