import QtQuick
import qs.components
import qs.services

// The last things copied, as tiles to click, drag or drop files on.
Item {
    id: root

    Empty { anchors.centerIn: parent; visible: !Stash.items.length; icon: "inventory_2"; title: "Nothing kept yet"; sub: "Copy something, or drop files here" }
    GridView {
        id: grid
        anchors { fill: parent; bottomMargin: 34 }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        cellWidth: width / 4
        cellHeight: 76
        model: Stash.items.slice(0, 16)
        delegate: Item {
            id: cell
            required property var modelData
            width: grid.cellWidth
            height: grid.cellHeight
            Hot {
                anchors { fill: parent; margins: 3 }
                radius: 13
                label: "Copy " + Stash.title(cell.modelData)
                onAct: { Stash.copy(cell.modelData); Ui.close(); }
                Card { anchors.fill: parent; radius: 13; z: -1 }
                Shot { visible: cell.modelData.kind === "image"; anchors.fill: parent; radius: 13; item: cell.modelData.kind === "image" ? cell.modelData : null }
                Rectangle {
                    readonly property var swatch: Stash.color(cell.modelData)
                    anchors.fill: parent
                    visible: swatch !== null
                    radius: 13
                    color: swatch ?? "transparent"
                }
                Icon { visible: cell.modelData.kind !== "image" && !Stash.color(cell.modelData); x: 9; y: 8; name: Stash.glyph(cell.modelData); size: 16; color: Theme.dim }
                Txt { visible: cell.modelData.kind !== "image"; x: 9; y: 28; width: parent.width - 16; height: 36; text: Stash.title(cell.modelData); size: 11.5; wrapMode: Text.WrapAnywhere; maximumLineCount: 2; verticalAlignment: Text.AlignTop }
            }
        }
    }
    DropArea {
        id: drop
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: event => { if (event.hasUrls) { Stash.addFiles(event.urls); event.accept(Qt.CopyAction); } }
        Rectangle { anchors.fill: parent; radius: 16; visible: drop.containsDrag; color: Theme.fade(Theme.accent, 0.2); border { width: 2; color: Theme.accent } }
    }
    Btn { anchors { right: parent.right; bottom: parent.bottom } kind: "quiet"; implicitHeight: 28; text: "Show all"; onAct: Ui.show("clips", Ui.screen) }
}
