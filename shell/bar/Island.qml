import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// One piece of glass on the bar.
Item {
    id: root

    required property string key
    required property var bar
    readonly property bool pill: key === "pill"
    readonly property var place: bar.now.find(p => p.key === key) ?? null
    readonly property bool grown: Ui.attached === bar.screen.name + "/" + key
    readonly property bool there: place !== null && content.implicitWidth > 0 && !grown
    readonly property real natural: content.implicitWidth
    readonly property bool dragged: drag.active
    property bool settled: false

    x: drag.active ? drag.from + drag.activeTranslation.x : place?.x ?? x
    width: natural
    height: content.item?.implicitHeight || (pill ? bar.pillHeight : bar.islandHeight)
    y: (bar.bottom ? bar.line + (pill ? bar.pillHeight : bar.islandHeight) / 2 - height : bar.line - (pill ? bar.pillHeight : bar.islandHeight) / 2) + away
    z: drag.active ? 2 : 0
    opacity: there ? 1 : 0
    // A grown island hands over to the panel at once; one that has to make room fades.
    Behavior on opacity { enabled: !root.grown && Ui.attached !== ""; NumberAnimation { duration: Motion.time(120) } }

    // When the bar hides itself, the pill still comes out for news.
    readonly property bool out: bar.out || pill && ["toast", "code", "shot", "volume", "brightness"].includes(Pill.kind)
    property real away: out ? 0 : (bar.bottom ? 1 : -1) * (height + 40)
    Behavior on away { enabled: Motion.on; Spring { kind: root.out ? [24, 0.7] : [24, 1] } }

    Behavior on x { enabled: Motion.on && root.settled && !drag.active; Spring { kind: Motion.panel } }
    Behavior on width { enabled: Motion.on && root.settled; Spring { kind: Motion.panel } }
    Behavior on height { enabled: Motion.on && root.settled; Spring { kind: Motion.panel } }
    Timer { interval: 400; running: true; onTriggered: root.settled = true }

    readonly property Region region: Region {
        x: Math.round(root.x)
        y: Math.round(root.y)
        width: root.there && root.opacity > 0.5 ? Math.round(root.width) : 0
        height: Math.round(root.height)
        radius: Math.round(root.height / 2)
    }

    Glass {
        anchors.fill: parent
        radius: height / 2
        screen: root.bar.screen
        origin: Qt.point(root.x, root.y + root.bar.top)
    }
    Item {
        anchors.fill: parent
        clip: root.pill || root.width < root.natural
        Loader {
            id: content
            anchors { top: parent.top; bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            source: Qt.resolvedUrl({ pill: "PillView", apps: "AppsView", status: "StatusView", workspaces: "WorkspacesView", github: "GithubView", ai: "AiView", tray: "TrayView" }[root.key] ?? "StatView") + ".qml"
            onLoaded: { item.bar = root.bar; item.key = root.key; }
        }
    }
    DragHandler {
        id: drag
        property real from: 0
        target: null
        yAxis.enabled: false
        dragThreshold: 14
        onActiveChanged: {
            if (active) from = root.place?.x ?? root.x;
            else root.bar.drop(root.key, root.x + root.width / 2);
        }
    }
}
