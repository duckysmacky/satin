import Quickshell.Wayland
import QtQuick
import qs.components
import qs.services
import "../logic/layout.js" as Layout

// Live pictures of all windows. Letting go of Alt goes to the chosen one, typing filters.
FocusScope {
    id: root

    property var screen
    readonly property var plan: Layout.grid(Switch.windows.length, screen.width * 0.86, screen.height * 0.74, 32)

    implicitWidth: Math.max(300, plan.cols * plan.w + 32)
    implicitHeight: (Switch.windows.length ? Math.ceil(Switch.windows.length / plan.cols) * plan.h : 120) + 32 + (Switch.filter ? 34 : 0)
    focus: true

    // The panel opens under a pointer that may just lie there. It chooses only once it moves.
    property var lying: null
    function pointed(i, at) {
        if (!lying) lying = at;
        else if (Math.abs(at.x - lying.x) + Math.abs(at.y - lying.y) > 3) { lying = Qt.point(-99, -99); Switch.at = i; }
    }

    Keys.onReleased: event => { if (event.key === Qt.Key_Alt) Switch.done(); }
    Keys.onPressed: event => {
        event.accepted = true;
        const n = plan.cols;
        if (event.key === Qt.Key_Escape) Switch.filter ? Switch.filter = "" : Ui.close();
        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Right) Switch.step(1);
        else if (event.key === Qt.Key_Backtab || event.key === Qt.Key_Left) Switch.step(-1);
        else if (event.key === Qt.Key_Down) Switch.at = Math.min(Switch.at + n, Switch.windows.length - 1);
        else if (event.key === Qt.Key_Up) Switch.at = Math.max(Switch.at - n, 0);
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) Switch.choose();
        else if (event.key === Qt.Key_Delete && Switch.windows.length) Switch.shut(Switch.windows[Switch.at]);
        else if (event.key === Qt.Key_Backspace) Switch.filter = Switch.filter.slice(0, -1);
        else if (/^[\x21-\x7e\u00a1-\uffff]$/.test(event.text) || event.text === " " && Switch.filter) Switch.filter += event.text;
        else event.accepted = false;
    }

    Row {
        visible: Switch.filter
        x: 26; y: 16
        height: 28
        spacing: 8
        Icon { name: "search"; size: 18; color: Theme.dim; height: parent.height }
        Txt { text: Switch.filter; size: 15; strong: true; height: parent.height }
    }
    Empty { anchors.centerIn: parent; visible: !Switch.windows.length; icon: "select_window"; title: Switch.filter ? "Nothing found" : "No windows" }
    Grid {
        x: 16; y: Switch.filter ? 50 : 16
        columns: root.plan.cols
        Repeater {
            model: Switch.windows
            Hot {
                id: tile
                required property var modelData
                required property int index
                readonly property bool on: index === Switch.at
                width: root.plan.w
                height: root.plan.h
                radius: 16
                glows: false
                activeFocusOnTab: false
                label: modelData.title
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                onPositionChanged: mouse => root.pointed(index, mapToItem(null, mouse.x, mouse.y))
                onAct: Switch.choose(index)
                onClicked: mouse => { if (mouse.button === Qt.MiddleButton) Switch.shut(modelData); }

                Rectangle { anchors { fill: parent; margins: 3 } radius: 16; color: tile.on ? Theme.raised : "transparent"; border { width: tile.on ? 2 : 0; color: Theme.accent } }
                Picture { x: 14; y: 11; size: 18; source: Apps.icon(Apps.entryOf(tile.modelData.appId)?.icon || tile.modelData.appId); name: tile.modelData.appId }
                Txt { x: 40; y: 8; width: parent.width - 54; height: 24; text: tile.modelData.title || tile.modelData.appId; size: 12.5; strong: tile.on }
                Item {
                    x: 12; y: 36
                    width: parent.width - 24
                    height: parent.height - 48
                    ScreencopyView { anchors.centerIn: parent; captureSource: tile.modelData; live: true; constraintSize: Qt.size(parent.width, parent.height) }
                }
            }
        }
    }
}
