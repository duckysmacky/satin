import QtQuick
import qs.components
import qs.services
import "../logic/words.js" as Words

FocusScope {
    id: root

    property var screen
    property string kind: "all"
    readonly property var items: {
        const q = search.text.trim().toLowerCase();
        return Stash.items.filter(i => (kind === "all" || (i.kind === "code" ? "text" : i.kind) === kind)
            && (!q || (Stash.title(i) + " " + (i.text ?? "") + " " + (i.files ?? []).join(" ")).toLowerCase().includes(q)));
    }
    readonly property var item: items[Math.min(list.currentIndex, items.length - 1)] ?? null

    implicitWidth: 800
    implicitHeight: 540

    function key(event) {
        const ctrl = event.modifiers & Qt.ControlModifier;
        event.accepted = true;
        if (event.key === Qt.Key_Down) list.currentIndex = Math.min(list.currentIndex + 1, items.length - 1);
        else if (event.key === Qt.Key_Up) list.currentIndex = Math.max(list.currentIndex - 1, 0);
        else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && item) { if (ctrl) { Stash.copy(item); Ui.close(); } else Stash.paste(item); }
        else if (event.key === Qt.Key_P && ctrl && item) Stash.pin(item);
        else if (event.key === Qt.Key_Delete && item && !search.text.length) Stash.remove(item);
        else if (event.key === Qt.Key_Tab) tabs.picked(tabs.items[(tabs.at + 1) % tabs.items.length].key);
        else event.accepted = false;
    }
    onItemsChanged: if (list.currentIndex < 0 && items.length) list.currentIndex = 0

    Row {
        id: head
        x: 18; y: 18
        spacing: 10
        Field { id: search; width: root.width - 36 - tabs.width - 10; height: 40; icon: "search"; size: 14; hint: "Search what you copied"; input.focus: true; input.Keys.onPressed: event => root.key(event); onTextChanged: list.currentIndex = 0 }
        Segments {
            id: tabs
            width: 320; height: 40
            items: [{ key: "all", name: "All" }, { key: "image", name: "Pictures" }, { key: "text", name: "Texts" }, { key: "files", name: "Files" }]
            current: root.kind
            onPicked: key => { root.kind = key; list.currentIndex = 0; }
        }
    }
    Empty { anchors.centerIn: parent; visible: !root.items.length; icon: "content_paste"; title: Stash.items.length ? "Nothing found" : "Nothing copied yet" }
    List {
        id: list
        x: 18; y: 70
        width: (root.width - 36) * 0.56
        height: root.height - 70 - 52
        model: root.items
        currentIndex: 0
        delegate: Hot {
            id: row
            required property var modelData
            required property int index
            readonly property bool on: ListView.isCurrentItem
            width: ListView.view.width - 8
            height: 50
            radius: 13
            activeFocusOnTab: false
            label: Stash.title(modelData)
            onEntered: list.currentIndex = index
            onAct: Stash.paste(modelData)
            Rectangle { anchors.fill: parent; radius: 13; color: Theme.raised; visible: row.on; z: -1 }
            Item {
                x: 9; y: 8
                width: 34; height: 34
                Shot { anchors.fill: parent; visible: row.modelData.kind === "image"; radius: 9; item: visible ? row.modelData : null }
                Rectangle {
                    readonly property var swatch: Stash.color(row.modelData)
                    anchors.fill: parent; radius: 9
                    visible: row.modelData.kind !== "image"
                    color: swatch ?? Theme.track
                    Icon { visible: !parent.swatch; anchors.centerIn: parent; name: Stash.glyph(row.modelData); size: 18; color: Theme.dim }
                }
            }
            Column {
                x: 54
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 54 - 70
                Txt { width: parent.width; text: Stash.title(row.modelData) }
                Txt { width: parent.width; visible: text; text: Stash.about(row.modelData); size: 11.5; color: Theme.dim }
            }
            Icon { anchors { right: parent.right; rightMargin: 62 } height: parent.height; visible: row.modelData.pinned; name: "keep"; filled: true; size: 14; color: Theme.accent }
            Txt { anchors { right: parent.right; rightMargin: 12 } height: parent.height; text: Words.ago(row.modelData.at, Clock.now.getTime()); size: 11.5; color: Theme.faint }
        }
    }
    Card {
        visible: root.item !== null
        x: list.x + list.width + 10
        y: 70
        width: root.width - x - 18
        height: list.height
        Shot { visible: root.item?.kind === "image"; anchors { fill: parent; margins: 12; bottomMargin: 58 } radius: 12; mode: Image.PreserveAspectFit; color: "transparent"; item: visible ? root.item : null }
        Scroll {
            visible: root.item?.kind !== "image"
            anchors { fill: parent; margins: 14; bottomMargin: 58 }
            Txt { width: parent.width; wrapMode: Text.Wrap; size: 12.5; verticalAlignment: Text.AlignTop; elide: Text.ElideNone; text: root.item ? (root.item.kind === "files" ? root.item.files.join("\n") : (root.item.text ?? "").slice(0, 6000)) : "" }
        }
        Row {
            anchors { bottom: parent.bottom; bottomMargin: 12; horizontalCenter: parent.horizontalCenter }
            spacing: 6
            Btn { text: "Copy"; icon: "content_copy"; onAct: { Stash.copy(root.item); Ui.close(); } }
            Btn { visible: !!root.item && Stash.link(root.item) !== ""; text: "Open"; icon: "open_in_new"; onAct: { const u = Stash.link(root.item); Ui.close(); Apps.url(u); } }
            Btn { text: root.item?.pinned ? "Unpin" : "Pin"; icon: "keep"; onAct: Stash.pin(root.item) }
            IconButton { icon: "delete"; label: "Delete"; onAct: Stash.remove(root.item) }
        }
    }
    Hints {
        x: 22
        anchors { bottom: parent.bottom; bottomMargin: 14 }
        keys: [["Enter", "Paste"], ["Ctrl Enter", "Copy"], ["Ctrl P", "Pin"], ["Del", "Delete"], ["Tab", "Next kind"]]
    }
    Btn { anchors { right: parent.right; rightMargin: 18; bottom: parent.bottom; bottomMargin: 11 } kind: "quiet"; implicitHeight: 30; visible: Stash.items.length > 0; text: "Clear all but pinned"; onAct: Stash.clear() }
}
