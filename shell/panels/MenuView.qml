import QtQuick
import qs.components
import qs.services

// A menu at a point of the screen, away from the nearer edge.
Glass {
    id: root

    property var menu
    readonly property var items: menu?.items ?? []

    still: true
    radius: 16
    width: Math.max(176, rows.implicitWidth + 12)
    height: rows.implicitHeight + 12
    x: Math.round(Math.min(Math.max((menu?.x ?? 0) - width / 2, 8), (screen?.width ?? 0) - width - 8))
    y: Math.round(Math.max(8, Math.min((menu?.y ?? 0) > (screen?.height ?? 0) / 2 ? menu.y - height : menu?.y ?? 0, (screen?.height ?? 0) - height - 8)))
    origin: Qt.point(x, y)
    focus: visible
    Keys.onEscapePressed: Ui.open ? Ui.menu = null : Ui.close()

    scale: visible ? 1 : 0.9
    transformOrigin: (menu?.y ?? 0) > (screen?.height ?? 0) / 2 ? Item.Bottom : Item.Top
    Behavior on scale { enabled: Motion.on; Spring { kind: Motion.panel; epsilon: 0.001 } }

    Column {
        id: rows
        x: 6
        y: 6
        Repeater {
            model: root.items
            Loader {
                id: row
                required property var modelData
                sourceComponent: modelData ? entry : line
                Component { id: line; Item { implicitWidth: 1; implicitHeight: 9; Rectangle { x: 8; y: 4; width: rows.width - 16; height: 1; color: Theme.line } } }
                Component {
                    id: entry
                    Hot {
                        readonly property color ink: row.modelData.bad ? Theme.bad : Theme.text
                        implicitWidth: text.implicitWidth + 58
                        implicitHeight: 34
                        width: Math.max(implicitWidth, root.width - 12)
                        radius: 10
                        label: row.modelData.name
                        Accessible.role: Accessible.MenuItem
                        onAct: {
                            const run = row.modelData.run;
                            Ui.menu = null;
                            run();
                        }
                        Icon { x: 10; width: 20; height: parent.height; name: row.modelData.icon ?? ""; size: 17; color: row.modelData.bad ? Theme.bad : Theme.dim }
                        Txt { id: text; x: 40; height: parent.height; text: row.modelData.name; color: parent.ink }
                    }
                }
            }
        }
    }
}
