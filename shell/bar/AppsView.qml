import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// Start and the apps. Icons grow when the pointer is near, give way when pressed and hop until their window is there.
Item {
    id: root

    property var bar
    property string key

    readonly property real slot: Config.bar.iconSize + 18
    readonly property var tasks: bar && Config.bar.apps ? Apps.on(bar.screen?.name) : []
    readonly property int room: Math.max(4, Math.floor((bar?.width ?? 0) * 0.42 / slot) - 1)
    readonly property var shown: tasks.length <= room ? tasks : tasks.slice(0, room - 1)

    implicitWidth: 10 + slot * (1 + shown.length + (tasks.length > shown.length ? 1 : 0))

    HoverHandler { id: near }

    component Slot: Hot {
        id: slot
        default property alias picture: body.data
        property bool hops: false
        readonly property real distance: near.hovered && Config.bar.magnify ? Math.abs(near.point.position.x - (x + width / 2 + 5)) : 999
        readonly property real grown: 1 + 0.3 * Math.pow(Math.max(0, 1 - distance / (root.slot * 1.9)), 1.5)

        width: root.slot
        height: row.height
        radius: 11
        glows: false
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        Item {
            id: body
            width: Config.bar.iconSize
            height: width
            x: (parent.width - width) / 2
            y: (parent.height - height) / 2 - 1
            transformOrigin: root.bar.bottom ? Item.Bottom : Item.Top
            scale: slot.grown * (slot.pressed ? 0.86 : 1)
            Behavior on scale { enabled: Motion.on; Spring { kind: slot.pressed || slot.distance > 900 ? Motion.follow : Motion.feedback; epsilon: 0.002 } }
            transform: Translate { id: air }
        }
        SequentialAnimation {
            running: slot.hops && Motion.springy
            loops: Animation.Infinite
            alwaysRunToEnd: true
            NumberAnimation { target: air; property: "y"; to: root.bar.bottom ? -11 : 11; duration: Motion.time(210); easing.type: Easing.OutCubic }
            NumberAnimation { target: air; property: "y"; to: 0; duration: Motion.time(190); easing.type: Easing.InCubic }
            NumberAnimation { target: air; property: "y"; to: root.bar.bottom ? -2 : 2; duration: Motion.time(70); easing.type: Easing.OutQuad }
            NumberAnimation { target: air; property: "y"; to: 0; duration: Motion.time(70); easing.type: Easing.InQuad }
        }
    }

    Row {
        id: row
        x: 5
        height: parent.height

        Slot {
            label: "Start"
            onAct: Ui.toggle("start", root.bar.screen.name)
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) root.bar.menu([...Power.actions.map(a => ({ name: a.name, icon: a.icon, run: () => Power.run(a.name) })), null, { name: "Settings", icon: "settings", run: () => Ui.show("settings", root.bar.screen.name) }], this);
            }
            // Four drops around a point.
            Grid {
                anchors.centerIn: parent
                columns: 2
                spacing: 2.4
                Repeater {
                    model: 4
                    Rectangle {
                        required property int index
                        width: Config.bar.iconSize * 0.29
                        height: width
                        radius: width * 0.38
                        color: index === 0 || index === 3 ? Theme.accent : Qt.tint(Theme.accent, Theme.fade(Theme.text, 0.55))
                    }
                }
            }
        }
        Repeater {
            model: ScriptModel { values: root.shown; objectProp: "id" }
            Slot {
                id: app
                required property var modelData
                readonly property var windows: modelData.windows
                readonly property bool active: windows.some(w => w.activated)
                readonly property bool alert: windows.some(w => Apps.urgent(w))

                label: modelData.name + (windows.length ? ", " + windows.length + (windows.length === 1 ? " window" : " windows") : "")
                hops: Apps.starting[modelData.id] ?? false
                onAct: { root.bar.preview.hide(); Apps.click(modelData); }
                onContainsMouseChanged: containsMouse ? root.bar.preview.point(app, modelData) : root.bar.preview.leave()
                onClicked: mouse => {
                    root.bar.preview.hide();
                    if (mouse.button === Qt.MiddleButton) {
                        if (Config.bar.middleCloses) windows.forEach(w => w.close());
                        else Apps.launch(modelData.entry);
                    } else if (mouse.button === Qt.RightButton) root.bar.menu(root.menuOf(modelData), app);
                }

                // Drawn as large as it can get, so that it stays sharp.
                Picture { anchors.centerIn: parent; size: parent.width * 1.3; scale: 1 / 1.3; source: app.modelData.icon; name: app.modelData.name; layer.enabled: Config.look.tintIcons; layer.effect: Accented {} }
                Rectangle {
                    parent: app
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: root.bar.bottom ? parent.height - 6 : 2.6
                    width: app.active ? 16 : app.windows.length > 1 ? 9 : 4
                    height: 3.4
                    radius: 1.7
                    visible: app.windows.length > 0
                    color: app.alert ? Theme.warn : app.active ? Theme.accent : Theme.faint
                    Behavior on width { enabled: Motion.on; Spring { kind: Motion.panel } }
                }
            }
        }
        Slot {
            visible: root.tasks.length > root.shown.length
            label: "More apps"
            onAct: Switch.step(1)
            Icon { anchors.centerIn: parent; name: "more_horiz"; size: 20; color: Theme.bar(Theme.dim) }
        }
    }

    function menuOf(t) {
        const pinned = Config.bar.pins.includes(t.id);
        return [
            ...(t.entry?.actions ?? []).slice(0, 6).map(a => ({ name: a.name, icon: "arrow_outward", run: () => Apps.exec(a.command, "", false) })),
            ...(t.entry?.actions.length ? [null] : []),
            ...(t.entry ? [{ name: t.windows.length ? "New window" : "Open", icon: "add", run: () => Apps.launch(t.entry) }] : []),
            { name: pinned ? "Unpin" : "Pin to the bar", icon: pinned ? "keep_off" : "keep", run: () => Apps.togglePin(t.id) },
            ...(t.windows.length ? [{ name: t.windows.length > 1 ? "Close all windows" : "Close", icon: "close", bad: true, run: () => t.windows.forEach(w => w.close()) }] : []),
        ];
    }
}
