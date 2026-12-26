import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// Apps at rest, one search for everything as soon as something is typed.
FocusScope {
    id: root

    property var screen
    readonly property bool searching: Search.query.trim() !== ""
    readonly property var pinned: {
        const own = Config.bar.startPins.map(id => Apps.entryOf(id)).filter(e => e);
        return own.length ? own : Apps.all.filter(e => Config.bar.pins.includes(e.id));
    }
    readonly property bool everything: Ui.page === "all" || !pinned.length
    readonly property var tiles: everything ? Apps.all : pinned
    property int at: 0
    property int step: -1        // which of the result's further actions, -1 for itself
    readonly property var result: Search.results[Math.min(at, Search.results.length - 1)] ?? null

    implicitWidth: searching ? 800 : 640
    implicitHeight: searching ? 18 + 48 + 12 + 7 * 52 + 50 : rest.implicitHeight + 18 + 48 + 14 + 58
    Component.onCompleted: { Search.query = ""; Search.loadRecent(); }
    onSearchingChanged: { at = 0; step = -1; }

    function key(event) {
        event.accepted = true;
        const n = searching ? Search.results.length : tiles.length, by = searching ? 1 : 6;
        if (event.key === Qt.Key_Down) { at = Math.min(at + by, n - 1); step = -1; }
        else if (event.key === Qt.Key_Up) { at = Math.max(at - by, 0); step = -1; }
        else if (event.key === Qt.Key_Tab && searching) step = step + 1 >= (result?.more.length ?? 0) ? -1 : step + 1;
        else if (!searching && event.key === Qt.Key_Right) at = Math.min(at + 1, n - 1);
        else if (!searching && event.key === Qt.Key_Left) at = Math.max(at - 1, 0);
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (searching && result) (step >= 0 ? result.more[step] : result).act();
            else if (!searching && tiles[at]) { const e = tiles[at]; Ui.close(); Apps.launch(e); }
        } else event.accepted = false;
    }

    Field {
        id: field
        x: 18; y: 18
        width: root.width - 36
        height: 48
        radius: 16
        size: 15
        icon: "search"
        hint: "Search apps, files and the web"
        input.focus: true
        input.Keys.onPressed: event => root.key(event)
        onTextChanged: { Search.query = text; root.at = 0; root.step = -1; }
    }

    Column {
        id: rest
        visible: !root.searching
        x: 18; y: 18 + 48 + 14
        width: root.width - 36
        spacing: 8

        Item {
            width: parent.width
            height: 30
            Txt { x: 6; height: parent.height; text: root.everything ? "All apps" : "Pinned"; strong: true }
            Btn { anchors.right: parent.right; visible: root.pinned.length > 0 && Config.search.allApps; kind: "quiet"; implicitHeight: 30; text: root.everything ? "Pinned" : "All apps"; onAct: { Ui.page = root.everything ? "" : "all"; root.at = 0; } }
        }
        GridView {
            id: grid
            width: parent.width
            height: root.everything ? 4 * cellHeight : Math.min(3, Math.ceil(root.pinned.length / 6)) * cellHeight
            cellWidth: Math.floor(width / 6)
            cellHeight: 92
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height
            model: ScriptModel { values: root.tiles }
            currentIndex: root.at
            onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)
            delegate: Hot {
                id: tile
                required property var modelData
                required property int index
                width: grid.cellWidth
                height: grid.cellHeight
                radius: 14
                activeFocusOnTab: false
                label: modelData.name
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onAct: { Ui.close(); Apps.launch(modelData); }
                onClicked: mouse => {
                    if (mouse.button !== Qt.RightButton) return;
                    const p = mapToItem(null, mouse.x, mouse.y);
                    Ui.popup(Search.appResult(modelData).more.map(m => ({ name: m.name, icon: m.glyph, run: m.act })), Ui.screen, p.x, p.y);
                }
                Rectangle { anchors.fill: parent; radius: 14; color: Theme.raised; visible: tile.index === root.at && root.at > 0; z: -1 }
                Picture { anchors.horizontalCenter: parent.horizontalCenter; y: 13; size: 40; source: Apps.icon(tile.modelData.icon); name: tile.modelData.name; scale: tile.pressed ? 0.88 : 1; Behavior on scale { enabled: Motion.on; Spring { kind: Motion.bounce; epsilon: 0.002 } } }
                Txt { x: 4; y: 62; width: parent.width - 8; horizontalAlignment: Text.AlignHCenter; text: tile.modelData.name; size: 12 }
            }
        }
        Txt { visible: files.count > 0; x: 6; height: 28; text: "Recent"; strong: true }
        Grid {
            columns: 2
            Repeater {
                id: files
                model: Config.search.recent && !root.everything ? Search.recent : []
                Hot {
                    id: file
                    required property string modelData
                    width: rest.width / 2
                    height: 46
                    radius: 13
                    label: Stash.base(modelData)
                    onAct: { Ui.close(); Apps.url(modelData); }
                    Rectangle { x: 8; y: 7; width: 32; height: 32; radius: 9; color: Theme.track; Icon { anchors.centerIn: parent; name: "draft"; size: 17; color: Theme.dim } }
                    Column {
                        x: 50
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 60
                        Txt { width: parent.width; text: Stash.base(file.modelData); size: 12.5 }
                        Txt { width: parent.width; text: file.modelData.replace(Config.home, "~").replace(/\/[^/]*$/, ""); size: 11; color: Theme.dim }
                    }
                }
            }
        }
    }

    Item {
        visible: root.searching
        x: 18; y: 18 + 48 + 12
        width: root.width - 36
        height: 7 * 52
        Column {
            width: parent.width * 0.6
            Repeater {
                model: Search.results
                Hot {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool on: index === root.at
                    width: parent.width
                    height: 50
                    radius: 13
                    activeFocusOnTab: false
                    label: modelData.title + ", " + modelData.kind
                    onEntered: { root.at = index; root.step = -1; }
                    onAct: modelData.act()
                    Rectangle { anchors.fill: parent; radius: 13; color: Theme.raised; visible: row.on; z: -1 }
                    Picture { x: 11; y: 10; size: 30; visible: row.modelData.kind === "App"; source: row.modelData.icon ?? ""; name: row.modelData.title }
                    Rectangle { x: 11; y: 10; width: 30; height: 30; radius: 9; color: Theme.track; visible: row.modelData.kind !== "App"; Icon { anchors.centerIn: parent; name: row.modelData.glyph ?? ""; size: 17; color: Theme.dim } }
                    Column {
                        x: 53
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 53 - 64
                        Txt { width: parent.width; text: row.modelData.title; strong: row.on }
                        Txt { width: parent.width; visible: text; text: row.modelData.sub; size: 11.5; color: Theme.dim }
                    }
                    Txt { anchors { right: parent.right; rightMargin: 12 } height: parent.height; text: row.modelData.kind; size: 11.5; color: Theme.faint }
                }
            }
        }
        Card {
            id: side
            visible: root.result !== null
            x: parent.width * 0.6 + 12
            width: parent.width - x
            height: parent.height
            readonly property var picked: root.result
            readonly property bool image: /\.(png|jpe?g|webp|gif|svg)$/i.test(picked?.path ?? "")
            Item {
                id: face
                width: parent.width
                height: side.image ? 150 : 96
                Photo { visible: side.image; anchors { fill: parent; margins: 12; bottomMargin: 6 } radius: 12; source: side.image ? "file://" + side.picked.path : "" }
                Picture { visible: side.picked?.kind === "App"; anchors.centerIn: parent; anchors.verticalCenterOffset: 6; size: 56; source: side.picked?.icon ?? ""; name: side.picked?.title ?? "" }
                Icon { visible: !side.image && side.picked?.kind !== "App"; anchors.centerIn: parent; anchors.verticalCenterOffset: 6; name: side.picked?.glyph ?? ""; size: 48; color: Theme.accent }
            }
            Txt { x: 14; y: face.height + 4; width: parent.width - 28; horizontalAlignment: Text.AlignHCenter; text: side.picked?.title ?? ""; size: 15; strong: true }
            Txt { x: 14; y: face.height + 25; width: parent.width - 28; horizontalAlignment: Text.AlignHCenter; text: side.picked?.sub ?? ""; size: 12; color: Theme.dim }
            Column {
                x: 8
                anchors { bottom: parent.bottom; bottomMargin: 8 }
                width: parent.width - 16
                Repeater {
                    model: side.picked?.more ?? []
                    Hot {
                        id: action
                        required property var modelData
                        required property int index
                        width: parent.width
                        height: 34
                        radius: 11
                        activeFocusOnTab: false
                        label: modelData.name
                        onAct: modelData.act()
                        Rectangle { anchors.fill: parent; radius: 11; color: Theme.raised; visible: action.index === root.step; z: -1 }
                        Icon { x: 10; width: 20; height: parent.height; name: action.modelData.glyph; size: 16; color: Theme.dim }
                        Txt { x: 40; width: parent.width - 50; height: parent.height; text: action.modelData.name; size: 12.5 }
                    }
                }
            }
        }
    }

    Hints { visible: root.searching; x: 24; anchors { bottom: parent.bottom; bottomMargin: 15 } keys: [["Enter", root.step >= 0 ? root.result?.more[root.step]?.name ?? "" : root.result?.kind === "Copy" ? "Copy" : "Open"], ["Up Down", "Choose"], ["Tab", "More"], ["Esc", "Close"]] }
    Item {
        visible: !root.searching
        x: 18
        anchors { bottom: parent.bottom; bottomMargin: 12 }
        width: root.width - 36
        height: 38
        Rectangle {
            id: avatar
            x: 6; y: 3
            width: 32; height: 32; radius: 16
            color: Theme.accent
            Txt { anchors.centerIn: parent; text: (user.text[0] ?? "").toUpperCase(); strong: true; color: Theme.onAccent }
        }
        Txt { id: user; x: 48; height: parent.height; text: Config.general.name || Quickshell.env("USER"); strong: true }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 4
            IconButton { width: 36; height: 36; icon: "settings"; label: "Settings"; onAct: Ui.show("settings", Ui.screen) }
            Repeater {
                model: Power.actions
                IconButton { required property var modelData; width: 36; height: 36; icon: modelData.icon; label: modelData.name; onAct: { Ui.close(); Power.run(modelData.name); } }
            }
        }
    }
}
