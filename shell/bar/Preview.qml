import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Live pictures of an app's windows above its icon, or just its name.
PopupWindow {
    id: root

    required property var bar
    property var task: null
    property Item over: null
    readonly property var windows: task?.windows ?? []
    readonly property bool pictures: Config.bar.previews && windows.length > 0
    readonly property real reach: 34

    function point(item, t) {
        away.stop();
        if (visible) { over = item; task = t; return; }
        wait.item = item;
        wait.task = t;
        wait.restart();
    }
    function leave() { wait.stop(); away.restart(); }
    function hide() { wait.stop(); away.stop(); visible = false; }

    visible: false
    color: "transparent"
    implicitWidth: Math.max(1, box.width + 2 * reach)
    implicitHeight: Math.max(1, box.height + 2 * reach)
    anchor {
        window: root.bar
        rect {
            x: over ? over.mapToItem(null, over.width / 2, 0).x : 0
            y: root.bar.bottom ? root.bar.line - root.bar.pillHeight / 2 - 4 + root.reach : root.bar.line + root.bar.pillHeight / 2 + 4 - root.reach
            width: 1; height: 1
        }
        edges: root.bar.bottom ? Edges.Top : Edges.Bottom
        gravity: root.bar.bottom ? Edges.Top : Edges.Bottom
        adjustment: PopupAdjustment.SlideX
    }
    mask: Region { x: Math.round(box.x); y: Math.round(box.y); width: Math.round(box.width); height: Math.round(box.height) }
    BackgroundEffect.blurRegion: Theme.glass === "live" ? region : null
    Region { id: region; x: Math.round(box.x); y: Math.round(box.y); width: Math.round(box.width); height: Math.round(box.height); radius: box.radius }

    Timer {
        id: wait
        property Item item
        property var task
        interval: 320
        onTriggered: { if (Ui.open || Ui.menu) return; root.over = item; root.task = task; root.visible = true; }
    }
    Timer { id: away; interval: 180; onTriggered: root.visible = hover.hovered }
    // The last window was closed from here, or the app is gone.
    onTaskChanged: if (visible && Config.bar.previews && task && !task.windows.length && hover.hovered) hide()

    Glass {
        id: box
        x: root.reach
        y: root.reach
        width: content.implicitWidth + (root.pictures ? 16 : 28)
        height: content.implicitHeight + (root.pictures ? 16 : 16)
        radius: root.pictures ? 18 : height / 2
        screen: root.bar.screen
        origin: Qt.point((root.over?.mapToItem(null, root.over.width / 2, 0).x ?? 0) - width / 2, root.bar.top + root.bar.line - root.bar.pillHeight / 2 - 4 - height)

        scale: root.visible ? 1 : 0.94
        transformOrigin: root.bar.bottom ? Item.Bottom : Item.Top
        Behavior on scale { enabled: Motion.on; Spring { kind: Motion.panel; epsilon: 0.001 } }

        HoverHandler { id: hover; onHoveredChanged: hovered ? away.stop() : away.restart() }
        Row {
            id: content
            anchors.centerIn: parent
            spacing: 6
            Txt { visible: !root.pictures; text: root.task?.name ?? ""; size: 12.5 }
            Repeater {
                model: root.pictures ? root.windows.slice(0, 6) : []
                Hot {
                    id: card
                    required property var modelData
                    width: 212
                    height: 156
                    radius: 13
                    label: modelData.title
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onAct: { root.hide(); Apps.focus(modelData); }
                    onClicked: mouse => { if (mouse.button === Qt.MiddleButton) modelData.close(); }

                    Txt { x: 10; y: 5; width: parent.width - 42; height: 22; text: card.modelData.title; size: 12; strong: card.modelData.activated }
                    IconButton { anchors { right: parent.right; rightMargin: 4 } y: 4; width: 24; height: 24; icon: "close"; size: 14; label: "Close"; onAct: card.modelData.close() }
                    Item {
                        x: 7; y: 31
                        width: parent.width - 14
                        height: parent.height - 38
                        ScreencopyView {
                            anchors.centerIn: parent
                            captureSource: root.visible ? card.modelData : null
                            live: true
                            constraintSize: Qt.size(parent.width, parent.height)
                        }
                    }
                }
            }
        }
    }
}
