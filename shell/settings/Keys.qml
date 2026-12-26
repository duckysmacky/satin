import Quickshell.Io
import QtQuick
import qs.components
import qs.services

// What Hyprland really has bound, as far as it is described.
Page {
    id: root

    property var binds: []

    function keys(b) {
        const mods = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]].filter(m => b.modmask & m[0]).map(m => m[1]);
        return [...mods, (b.key || "code " + b.keycode).replace(/^(\w)/, c => c.toUpperCase())].join(" + ");
    }

    Process {
        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector { onStreamFinished: { try { root.binds = JSON.parse(text).filter(b => b.description); } catch (e) { root.binds = []; } } }
    }
    Note { text: "They are set in ~/.config/hypr/shells/satin.lua." }
    Repeater {
        model: root.binds
        Item {
            id: row
            required property var modelData
            width: root.width
            height: 34
            Txt { x: 4; height: parent.height; width: parent.width * 0.55; text: row.modelData.description }
            Rectangle {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: name.implicitWidth + 18; height: 24; radius: 8
                color: Theme.track
                Txt { id: name; anchors.centerIn: parent; text: root.keys(row.modelData); size: 12; color: Theme.dim }
            }
        }
    }
}
