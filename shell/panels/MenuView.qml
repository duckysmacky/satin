import Quickshell
import Quickshell.Widgets
import QtQml
import QtQuick
import qs.components
import qs.services

// A menu at a point of the screen, away from the nearer edge: Satin's own, or that of a tray icon.
Glass {
    id: root

    property var menu
    readonly property var tray: menu?.tray ?? null
    property var trail: []      // the submenus that were opened on the way
    readonly property var items: tray ? (levels.last?.children.values ?? []).map(entryOf) : menu?.items ?? []
    // Without any of them the text moves to the edge.
    readonly property bool icons: items.some(i => i && (i.icon || i.picture))
    readonly property bool above: menu?.above ?? (menu?.y ?? 0) > (screen?.height ?? 0) / 2
    readonly property real room: Math.max(0, above ? (menu?.y ?? 0) - 8 : (screen?.height ?? 0) - (menu?.y ?? 0) - 8)
    onTrayChanged: trail = []

    function entryOf(e) {
        if (e.isSeparator) return null;
        const box = e.buttonType === QsMenuButtonType.CheckBox, radio = e.buttonType === QsMenuButtonType.RadioButton, on = e.checkState === Qt.Checked;
        return {
            name: e.text, picture: e.icon, off: !e.enabled, more: e.hasChildren, on: on,
            icon: box ? (on ? "check_box" : "check_box_outline_blank") : radio ? (on ? "radio_button_checked" : "radio_button_unchecked") : "",
            run: () => {
                if (e.hasChildren) trail = [...trail, e];
                else {
                    e.triggered();
                    Ui.menu = null;
                }
            },
        };
    }
    // An entry is gone as soon as the menu it is from closes, so all of them stay open.
    Instantiator {
        id: levels
        property var last: null
        model: ScriptModel { values: root.tray ? [root.tray.menu, ...root.trail] : [] }
        QsMenuOpener { required property var modelData; menu: modelData }
        onObjectAdded: last = objectAt(count - 1)
        onObjectRemoved: Qt.callLater(() => last = objectAt(count - 1))
    }

    FontMetrics { id: letters; font { family: Theme.font; pixelSize: 13 } }

    still: true
    radius: 16
    width: Math.min(360, Math.max(176, 12 + (icons ? 40 : 12) + Math.ceil(Math.max(0, ...items.map(i => i ? letters.advanceWidth(i.name) + (i.more ? 34 : 18) : 0)))))
    height: Math.min(room, rows.y + rows.implicitHeight + 12)
    x: Math.round(Math.min(Math.max((menu?.x ?? 0) - width / 2, 8), (screen?.width ?? 0) - width - 8))
    y: Math.round(Math.max(8, Math.min(above ? (menu?.y ?? 0) - height : menu?.y ?? 0, (screen?.height ?? 0) - height - 8)))
    origin: Qt.point(x, y)
    focus: visible
    Keys.onEscapePressed: trail.length ? trail = trail.slice(0, -1) : Ui.open ? Ui.menu = null : Ui.close()

    scale: visible ? 1 : 0.9
    transformOrigin: above ? Item.Bottom : Item.Top
    Behavior on scale { enabled: Motion.on; Spring { kind: Motion.panel; epsilon: 0.001 } }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    Scroll {
        anchors { fill: parent; margins: 6 }

        // Whose menu it is, or the way back out of a submenu.
        Hot {
            id: head
            readonly property bool deep: root.trail.length > 0
            visible: root.tray !== null
            enabled: deep
            width: root.width - 12
            height: 34
            radius: 10
            label: "Back"
            onAct: root.trail = root.trail.slice(0, -1)
            Icon { visible: head.deep; x: 8; width: 20; height: parent.height; name: "chevron_left"; size: 18; color: Theme.dim }
            IconImage { visible: !head.deep; x: 10; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; source: root.tray ? Apps.trayIcon(root.tray) : "" }
            Txt {
                x: 36
                width: parent.width - 46
                height: parent.height
                text: head.deep ? root.trail[root.trail.length - 1].text : root.tray?.tooltipTitle || root.tray?.title || (root.tray?.id ?? "")
                size: 12
                strong: true
                color: Theme.dim
            }
        }
        Column {
            id: rows
            y: head.visible ? 36 : 0
            Repeater {
                model: root.items
                Loader {
                    id: row
                    required property var modelData
                    sourceComponent: modelData ? entry : rule
                    Component { id: rule; Item { implicitWidth: 1; implicitHeight: 9; Rectangle { x: 8; y: 4; width: root.width - 28; height: 1; color: Theme.line } } }
                    Component {
                        id: entry
                        Hot {
                            readonly property var it: row.modelData
                            implicitHeight: 34
                            width: root.width - 12
                            radius: 10
                            enabled: !it.off
                            opacity: it.off ? 0.45 : 1
                            label: it.name
                            Accessible.role: Accessible.MenuItem
                            onAct: {
                                const run = it.run;
                                if (!root.tray) Ui.menu = null;
                                run();
                            }
                            Icon { x: 10; width: 20; height: parent.height; name: it.icon ?? ""; size: 17; filled: it.on ?? false; color: it.bad ? Theme.bad : it.on ? Theme.accent : Theme.dim }
                            IconImage { visible: !it.icon && !!it.picture; x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; source: it.picture ?? "" }
                            Txt { x: root.icons ? 40 : 12; width: parent.width - x - (it.more ? 30 : 10); height: parent.height; text: it.name; color: it.bad ? Theme.bad : Theme.text }
                            Icon { visible: it.more ?? false; anchors.right: parent.right; anchors.rightMargin: 8; width: 18; height: parent.height; name: "chevron_right"; size: 17; color: Theme.dim }
                        }
                    }
                }
            }
        }
    }
}
