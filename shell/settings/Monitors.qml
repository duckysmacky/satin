import Quickshell
import QtQuick
import qs.components
import qs.services
import "../logic/displays.js" as Logic

Page {
    id: root

    property string chosen: Ui.screen
    readonly property var list: Displays.list
    readonly property var m: list.find(d => d.name === chosen) ?? list[0] ?? null
    readonly property var placed: Logic.placed(list)
    readonly property bool only: !!m && placed.length === 1 && placed[0].name === m.name

    Component.onCompleted: Displays.look()

    function pick(item, choices) {
        const p = item.mapToItem(null, item.width / 2, 0);
        const h = Quickshell.screens.find(s => s.name === Ui.screen)?.height ?? 0;
        const below = p.y + item.height / 2 < h / 2;
        Ui.popup(choices, Ui.screen, p.x, below ? p.y + item.height + 4 : p.y - 4, !below);
    }
    function percent(s) { return Math.round(s * 100) + "%"; }

    Card {
        visible: Displays.before !== null
        width: parent.width
        height: 62
        radius: 14
        color: Theme.fade(Theme.accent, 0.22)
        Column {
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            Txt { text: "Keep it like this?"; strong: true }
            Txt { text: "Goes back in " + Displays.left + " s"; size: 12; color: Theme.dim }
        }
        Row {
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            spacing: 8
            Btn { text: "Go back"; onAct: Displays.back() }
            Btn { text: "Keep"; kind: "primary"; onAct: Displays.keep() }
        }
    }

    Card {
        id: map
        width: parent.width
        height: 250
        radius: 18

        readonly property real wide: Math.max(1, ...root.placed.map(d => d.x + Logic.size(d).w))
        readonly property real tall: Math.max(1, ...root.placed.map(d => d.y + Logic.size(d).h))
        readonly property real zoom: Math.min((width - 90) / wide, (height - 60) / tall)
        readonly property point corner: Qt.point((width - wide * zoom) / 2, (height - tall * zoom) / 2)

        Repeater {
            model: ScriptModel { values: root.placed.map(d => d.name) }
            Hot {
                id: tile
                required property string modelData
                readonly property var d: root.placed.find(p => p.name === modelData) ?? null
                readonly property bool on: root.m?.name === modelData
                readonly property real homeX: map.corner.x + (d?.x ?? 0) * map.zoom
                readonly property real homeY: map.corner.y + (d?.y ?? 0) * map.zoom
                width: d ? Logic.size(d).w * map.zoom : 0
                height: d ? Logic.size(d).h * map.zoom : 0
                radius: 12
                glows: false
                label: modelData
                z: drag.active ? 1 : 0
                preventStealing: true
                drag { target: root.placed.length > 1 ? tile : null; threshold: 4; smoothed: false }
                onPressed: root.chosen = modelData
                onAct: root.chosen = modelData
                onReleased: if (drag.active) Displays.place(modelData, (x - map.corner.x) / map.zoom, (y - map.corner.y) / map.zoom)

                Binding on x { when: !tile.drag.active; value: tile.homeX; restoreMode: Binding.RestoreNone }
                Binding on y { when: !tile.drag.active; value: tile.homeY; restoreMode: Binding.RestoreNone }

                Rectangle {
                    anchors { fill: parent; margins: 2 }
                    radius: 11
                    color: tile.on ? Theme.accent : Theme.raised
                    opacity: tile.drag.active ? 0.8 : 1
                }
                Column {
                    anchors.centerIn: parent
                    width: parent.width - 16
                    Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: tile.modelData; strong: true; color: tile.on ? Theme.onAccent : Theme.text }
                    Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: tile.d ? tile.d.w + " x " + tile.d.h : ""; size: 11.5; color: tile.on ? Theme.fade(Theme.onAccent, 0.75) : Theme.dim }
                }
            }
        }
    }
    Note { visible: root.placed.length > 1; text: "Drag the screens to where they stand on your desk." }

    Segments { visible: root.list.length > 1; width: parent.width; items: root.list.map(d => ({ key: d.name, name: d.name })); current: root.m?.name; onPicked: key => root.chosen = key }

    Option {
        id: power
        visible: root.m !== null
        title: root.m?.about ?? ""
        sub: root.only ? "The only screen that is on" : root.m?.on ? "On" : "Off"
        Toggle { on: root.m?.on ?? false; opacity: root.only ? 0.4 : 1 }
        Hot { parent: power; anchors.fill: parent; enabled: !root.only; radius: 14; label: power.title; Accessible.role: Accessible.CheckBox; Accessible.checked: root.m?.on ?? false; onAct: Displays.change(root.m.name, { on: !root.m.on, mirror: "" }) }
    }
    Column {
        visible: root.m?.on ?? false
        width: parent.width
        spacing: 6
        Option {
            visible: (root.m?.modes.length ?? 0) > 1
            title: "Resolution"
            Btn {
                id: size
                text: root.m ? root.m.w + " x " + root.m.h : ""
                onAct: {
                    const seen = root.m.modes.filter((a, i, all) => all.findIndex(b => b.w === a.w && b.h === a.h) === i).sort((a, b) => b.w * b.h - a.w * a.h);
                    root.pick(size, seen.map(v => ({ name: v.w + " x " + v.h, icon: v.w === root.m.w && v.h === root.m.h ? "check" : "", run: () => {
                        const best = root.m.modes.filter(o => o.w === v.w && o.h === v.h).sort((a, b) => b.rate - a.rate)[0];
                        Displays.change(root.m.name, { w: v.w, h: v.h, rate: best.rate, scale: Logic.nearest(Logic.scales(v.w, v.h), root.m.scale) });
                    } })));
                }
            }
        }
        Option {
            readonly property var rates: root.m ? root.m.modes.filter(v => v.w === root.m.w && v.h === root.m.h).map(v => v.rate).filter((v, i, all) => all.indexOf(v) === i).sort((a, b) => b - a) : []
            id: refresh
            visible: rates.length > 1
            title: "Refresh rate"
            Btn { id: rate; text: root.m ? Number(root.m.rate.toFixed(2)) + " Hz" : ""; onAct: root.pick(rate, refresh.rates.map(v => ({ name: v + " Hz", icon: Math.abs(v - root.m.rate) < 0.02 ? "check" : "", run: () => Displays.change(root.m.name, { rate: v }) }))) }
        }
        Option {
            title: "Scale"
            sub: "How large everything on it is"
            Btn { id: scale; text: root.m ? root.percent(root.m.scale) : ""; onAct: root.pick(scale, Logic.scales(root.m.w, root.m.h).filter(s => s >= 0.75).map(s => ({ name: root.percent(s), icon: s === root.m.scale ? "check" : "", run: () => Displays.change(root.m.name, { scale: s }) }))) }
        }
        Option {
            title: "Rotation"
            Segments { width: 300; items: [{ key: 0, name: "None" }, { key: 1, name: "90" }, { key: 2, name: "180" }, { key: 3, name: "270" }]; current: (root.m?.transform ?? 0) % 4; onPicked: key => Displays.change(root.m.name, { transform: key }) }
        }
        Option {
            visible: root.list.length > 1 && !root.only
            title: "Shows the same as"
            Btn {
                id: mirror
                text: root.m?.mirror || "Nothing else"
                onAct: root.pick(mirror, [{ name: "Nothing else", icon: root.m.mirror ? "" : "check", run: () => Displays.change(root.m.name, { mirror: "" }) },
                    ...root.placed.filter(d => d.name !== root.m.name).map(d => ({ name: d.name, icon: root.m.mirror === d.name ? "check" : "", run: () => Displays.change(root.m.name, { mirror: d.name }) }))])
            }
        }
    }
    Note { text: "Kept for the next start as well. These take the place of the monitors in your own Hyprland configuration." }
}
