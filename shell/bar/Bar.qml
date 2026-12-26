import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.config
import qs.services
import "../logic/layout.js" as Layout

// The islands of one screen. The window is only a strip along the edge, so that nothing has to be drawn for the rest.
PanelWindow {
    id: root

    required property var modelData
    readonly property real gap: 8
    readonly property real margin: 8
    readonly property real islandHeight: 40
    readonly property real pillHeight: 46
    readonly property bool bottom: Config.bar.edge !== "top"
    readonly property real line: bottom ? height - margin - pillHeight / 2 : margin + pillHeight / 2
    readonly property real top: bottom ? screen.height - height : 0     // of the window on the screen
    readonly property real strip: margin * 2 - 4 + pillHeight

    property var widths: ({})
    readonly property var fixed: ["pill", "apps", "status"]
    readonly property var items: Config.bar.order.filter(k => widths[k] > 0).map(k => ({ key: k, w: widths[k] }))
    readonly property var placed: Layout.row(Layout.fit(items, width, gap, margin, fixed), width, gap)
    readonly property bool makesRoom: !Config.bar.floating && Ui.screen === screen.name && Ui.island !== "" && Ui.panelWidth > 0
    readonly property var now: {
        if (!makesRoom) return placed;
        // A panel stays over its island, and one from the side opens away from the pill.
        const at = placed.findIndex(p => p.key === Ui.island), pill = placed.findIndex(p => p.key === "pill");
        return Layout.grow(placed, Ui.island, Ui.panelWidth, at < pill ? 1 : at === pill ? 0.5 : 0, width, gap, margin);
    }

    readonly property bool open: Ui.open !== "" && Ui.screen === screen.name || Ui.menu?.screen === screen.name
    property bool out: true
    readonly property bool hides: Config.bar.autoHide || Game.on && Config.game.hideBar
    readonly property bool wanted: !hides || open || hover.hovered || preview.visible
    onWantedChanged: if (wanted) { leave.stop(); out = true; } else leave.restart()

    function rectOf(key) {
        const p = placed.find(i => i.key === key) ?? placed.find(i => i.key === "pill") ?? { x: width / 2 - 60, w: 120 };
        const h = p.key === "pill" ? pillHeight : islandHeight;
        return Qt.rect(p.x, top + line - h / 2, p.w, h);
    }
    // An island was let go with its middle at x.
    function drop(key, x) {
        const others = placed.filter(p => p.key !== key);
        const before = others.filter(p => p.x + p.w / 2 < x).map(p => p.key).pop();
        const order = Config.bar.order.filter(k => k !== key);
        order.splice(before ? order.indexOf(before) + 1 : 0, 0, key);
        Config.bar.order = order;
    }
    function menu(items, item, x) {
        const p = item.mapToItem(null, x ?? item.width / 2, 0);
        Ui.popup(items, screen.name, p.x, bottom ? top + line - pillHeight / 2 - 8 : line + pillHeight / 2 + 8);
    }

    screen: modelData
    color: "transparent"
    WlrLayershell.namespace: "satin-bar"
    WlrLayershell.layer: WlrLayer.Top
    anchors { left: true; right: true; bottom: root.bottom; top: !root.bottom }
    implicitHeight: 112
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Config.bar.autoHide || !Config.bar.reserve ? 0 : strip
    mask: Region { item: root.out ? reachable : edge }
    // Hyprland takes an empty region for the whole window.
    BackgroundEffect.blurRegion: Config.look.glass === "live" && regions.some(r => r.width > 0 && r.y < height && r.y + r.height > 0) ? blurred : null

    Component.onCompleted: Ui.bars = Object.assign({}, Ui.bars, { [screen.name]: root })
    Component.onDestruction: { const b = Object.assign({}, Ui.bars); delete b[modelData.name]; Ui.bars = b; }

    Region { id: blurred; regions: root.regions }
    property list<Region> regions

    Timer { id: leave; interval: 500; onTriggered: root.out = root.wanted }

    Item {
        id: reachable
        readonly property real tall: Math.max(root.pillHeight, pillItem?.height ?? 0) + root.margin
        readonly property var pillItem: Array.from({ length: repeater.count }, (_, i) => repeater.itemAt(i)).find(i => i?.pill) ?? null
        x: (root.now[0]?.x ?? 0) - 4
        width: root.now.length ? root.now[root.now.length - 1].x + root.now[root.now.length - 1].w - x + 4 : 0
        height: tall
        y: root.bottom ? root.height - tall : 0
    }
    Item { id: edge; width: root.width; height: 2; y: root.bottom ? root.height - 2 : 0 }

    Item {
        anchors.fill: parent
        HoverHandler { id: hover }

        Repeater {
            id: repeater
            model: ScriptModel { values: [...Config.bar.order] }
            Island {
                required property string modelData
                key: modelData
                bar: root
                onNaturalChanged: root.widths = Object.assign({}, root.widths, { [key]: Math.ceil(natural) })
            }
            onItemAdded: root.collect()
            onItemRemoved: Qt.callLater(root.collect)
        }
    }
    function collect() { regions = Array.from({ length: repeater.count }, (_, i) => repeater.itemAt(i)?.region).filter(r => r); }

    readonly property alias preview: preview
    Preview { id: preview; bar: root }
}
