import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Shows the open panel of one screen. It starts as the island it belongs to and grows from there; its glass is never
// resized with a window, which would tear. The window is only there while something is open.
PanelWindow {
    id: root

    required property var modelData
    readonly property var bar: Ui.bars[modelData.name] ?? null
    readonly property bool wanted: Ui.open !== "" && Ui.screen === modelData.name
    readonly property bool menu: Ui.menu !== null && Ui.menu.screen === modelData.name
    readonly property bool bottom: Config.bar.edge !== "top"
    readonly property bool grows: !Config.bar.floating && Ui.island !== "" && (bar?.placed.some(p => p.key === Ui.island) ?? false)

    property string what: ""        // the panel that is loaded
    property bool closing: false
    property bool attached: false   // the glass stands for an island of the bar
    property string from: ""
    property bool moving: false

    readonly property size room: Qt.size(screen.width - 16, screen.height - (Ui.centred ? 40 : grows ? 24 : 80))
    readonly property size full: Qt.size(Math.min(room.width, panel.item?.implicitWidth ?? 0), Math.min(room.height, panel.item?.implicitHeight ?? 0))
    readonly property rect target: {
        const w = full.width, h = full.height;
        if (Ui.centred || !bar) return Qt.rect(Math.round((screen.width - w) / 2), Math.max(8, Math.round((screen.height - h) / 2) - 12), w, h);
        const home = bar.rectOf(Ui.island);
        if (grows) {
            const at = bar.now.find(p => p.key === Ui.island);
            return Qt.rect(at?.x ?? home.x, bottom ? home.y + home.height - h : home.y, w, h);
        }
        const x = Math.min(Math.max(home.x + (home.width - w) / 2, 8), screen.width - w - 8);
        return Qt.rect(Math.round(x), bottom ? screen.height - 70 - h : 70, w, h);
    }
    onTargetChanged: if (wanted && what && !waiting) place(target)

    // `Ui.panelWidth` moves the neighbours, and those decide about the target.
    onFullChanged: if (wanted) Ui.panelWidth = full.width
    onWantedChanged: wanted ? enter() : leave()
    onMenuChanged: if (!menu && wanted) body.forceActiveFocus()
    Connections { target: Ui; function onOpenChanged() { if (root.wanted && root.what !== Ui.open) root.enter(); } }

    function place(r) {
        glass.x = r.x;
        glass.y = r.y;
        glass.width = r.width;
        glass.height = r.height;
    }
    function enter() {
        const fresh = !what || closing;
        const turning = closing;
        closing = false;
        gone.stop();
        rest.stop();
        what = Ui.open;
        panel.setSource(Qt.resolvedUrl(({ home: "Home", quick: "Quick", start: "Start", clips: "Clips", weather: "Weather", calendar: "Calendar", cpu: "Load", memory: "Load", disk: "Load", ai: "Ai",
            github: "Github", shot: "Shot", settings: "../settings/Settings", switcher: "Switcher" })[what] + "Panel.qml"), { screen: screen });
        Ui.panelWidth = full.width;

        if (fresh && !turning) {
            moving = false;
            if (grows) place(bar.rectOf(Ui.island));
            else place(Qt.rect(target.x + target.width * 0.03, target.y + (bottom && !Ui.centred ? 26 : -10), target.width * 0.94, target.height * 0.95));
            glass.opacity = grows ? 1 : 0;
            moving = true;
        }
        attached = grows;
        from = Ui.island;
        body.opacity = 0;
        if (!fresh || turning) return go();
        // The island stays until this window is really on the screen.
        waiting = true;
        late.restart();
    }
    property bool waiting: false
    Connections { target: glass.Window.window; enabled: root.waiting; function onFrameSwapped() { root.go(); } }
    Timer { id: late; interval: 150; onTriggered: if (root.waiting) root.go() }

    function go() {
        waiting = false;
        if (!wanted) return;
        Ui.attached = attached ? screen.name + "/" + from : "";
        glass.opacity = 1;
        place(target);
        show.restart();
    }
    function leave() {
        if (!what) return;
        closing = true;
        waiting = false;
        show.stop();
        body.opacity = 0;
        if (attached && bar) place(bar.rectOf(from));
        else {
            place(Qt.rect(glass.x + glass.width * 0.02, glass.y + (bottom ? 14 : -14), glass.width * 0.96, glass.height * 0.97));
            glass.opacity = 0;
        }
        gone.restart();
    }
    Timer {
        id: gone
        interval: Motion.on ? Motion.time(root.attached ? 270 : 150) : 1
        onTriggered: {
            if (Ui.attached.startsWith(root.modelData.name + "/")) Ui.attached = "";
            if (!Ui.open) Ui.panelWidth = 0;
            rest.restart();
        }
    }
    // By now the island is back underneath.
    Timer {
        id: rest
        interval: 40
        onTriggered: {
            root.closing = false;
            root.what = "";
            root.moving = false;
            panel.source = "";
        }
    }
    SequentialAnimation {
        id: show
        PauseAnimation { duration: Motion.time(50) }
        NumberAnimation { target: body; property: "opacity"; to: 1; duration: Motion.time(150) }
    }

    screen: modelData
    visible: what !== "" || menu
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "satin-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: wanted || menu ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region {
        Region { item: root.wanted ? glass : null }
        Region { x: Math.round(list.x); y: Math.round(list.y); width: root.menu ? Math.round(list.width) : 0; height: Math.round(list.height) }
    }
    // Hyprland takes an empty region for the whole window.
    readonly property bool solid: what !== "" && glass.opacity > 0.4
    BackgroundEffect.blurRegion: Theme.glass === "live" && (solid || menu) ? blurred : null
    Region {
        id: blurred
        Region { x: Math.round(glass.x); y: Math.round(glass.y); width: root.solid ? Math.round(glass.width) : 0; height: Math.round(glass.height); radius: Math.round(glass.radius) }
        Region { x: Math.round(list.x); y: Math.round(list.y); width: root.menu ? Math.round(list.width) : 0; height: Math.round(list.height); radius: list.radius }
    }

    HyprlandFocusGrab {
        active: root.wanted || root.menu
        windows: [root, ...Object.values(Ui.bars)]
        onCleared: Ui.close()
    }

    Glass {
        id: glass
        visible: root.what !== ""
        radius: Math.min(26, Math.min(width, height) / 2)
        screen: root.modelData
        origin: Qt.point(x, y)
        Behavior on x { enabled: root.moving && Motion.on; Spring { kind: root.closing ? Motion.retreat : Motion.panel } }
        Behavior on y { enabled: root.moving && Motion.on; Spring { kind: root.closing ? Motion.retreat : Motion.panel } }
        Behavior on width { enabled: root.moving && Motion.on; Spring { kind: root.closing ? Motion.retreat : Motion.panel } }
        Behavior on height { enabled: root.moving && Motion.on; Spring { kind: root.closing ? Motion.retreat : Motion.panel } }
        Behavior on opacity { enabled: root.moving && Motion.on; NumberAnimation { duration: Motion.time(110) } }

        // Clicks beside the buttons end here.
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Ui.menu = null }
        FocusScope {
            id: body
            anchors.fill: parent
            clip: true
            focus: true
            Keys.onEscapePressed: Ui.menu ? Ui.menu = null : Ui.close()
            Behavior on opacity { enabled: root.closing; NumberAnimation { duration: Motion.time(80) } }

            // The content waits where it will be; the glass uncovers it.
            Loader {
                id: panel
                focus: true
                onLoaded: item.focus = true
                x: root.closing ? 0 : Math.round(root.target.x - glass.x)
                y: root.closing ? 0 : Math.round(root.target.y - glass.y)
                width: root.full.width
                height: root.full.height
            }
        }
    }
    MenuView {
        id: list
        screen: root.modelData
        visible: root.menu
        menu: root.menu ? Ui.menu : null
    }
}
