import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Notifications away from the pill: at the top or in a corner, the newest next to the edge.
PanelWindow {
    id: root

    readonly property string place: Config.alerts.place
    readonly property bool bottom: place.startsWith("bottom")
    readonly property bool left: place.endsWith("left")
    readonly property bool right: place.endsWith("right")
    readonly property real margin: 40      // room for the shadow
    readonly property real edge: 10        // between the cards and the edge
    readonly property real card: 380
    // The compositor moves the window past the bar.
    readonly property real past: Config.bar.reserve && !Config.bar.autoHide && (Config.bar.edge !== "top") === bottom ? Ui.bars[screen?.name]?.strip ?? 0 : 0

    property var shown: []                 // Notes.popups and those on their way out
    readonly property var list: Notes.popups
    onListChanged: {
        const fresh = list.filter(i => !shown.includes(i));
        // They come to where the user is.
        if (fresh.length) screen = Quickshell.screens.find(s => s.name === Ui.focusedScreen) ?? Quickshell.screens[0];
        shown = [...fresh, ...shown];
        if (shown.length > list.length) sweep.restart();
    }
    Timer { id: sweep; interval: Motion.on ? Motion.time(240) : 1; onTriggered: root.shown = root.list }

    property var heights: ({})
    readonly property var offsets: {
        const out = {};
        let y = edge;
        for (const i of list) {
            out[i.id] = y;
            y += (heights[i.id] ?? 70) + 10;
        }
        return out;
    }

    visible: shown.length > 0
    color: "transparent"
    anchors { top: !root.bottom; bottom: root.bottom; left: root.left; right: root.right }
    implicitWidth: card + 2 * margin
    implicitHeight: Math.round((screen?.height ?? 1080) * 0.7)
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.namespace: "satin-popups"
    WlrLayershell.layer: WlrLayer.Overlay

    property list<Region> regions
    function collect() { regions = Array.from({ length: repeater.count }, (_, i) => repeater.itemAt(i)?.region).filter(r => r); }
    mask: Region { regions: root.regions }
    // Hyprland takes an empty region for the whole window.
    BackgroundEffect.blurRegion: Theme.glass === "live" && regions.length > 0 ? blurred : null
    Region { id: blurred; regions: root.regions }

    Repeater {
        id: repeater
        model: ScriptModel { values: root.shown }
        onItemAdded: root.collect()
        onItemRemoved: Qt.callLater(root.collect)

        Glass {
            id: card
            required property var modelData
            readonly property var note: modelData
            readonly property bool leaving: !Notes.popups.includes(note)
            readonly property bool away: leaving || !ready
            property bool ready: false
            property real slot: root.offsets[note.id] ?? root.edge
            // Its slot is gone as soon as it leaves.
            property real kept: slot
            onSlotChanged: if (!leaving) kept = slot
            readonly property real homeX: root.left ? root.edge : root.right ? root.width - width - root.edge : root.margin
            readonly property real homeY: root.bottom ? root.height - height - kept : kept
            readonly property Region region: Region { x: Math.round(card.x); y: Math.round(card.y); width: Math.round(card.width); height: Math.round(card.height); radius: card.radius }

            width: root.card
            height: text.height + 26
            radius: 22
            screen: root.screen
            origin: Qt.point((root.left ? 0 : root.right ? screen.width - root.width : (screen.width - root.width) / 2) + x, (root.bottom ? screen.height - root.past - root.height : root.past) + y)
            x: away && (root.left || root.right) ? (root.left ? -width - 20 : root.width + 20) : homeX
            y: away && !root.left && !root.right ? -height - 20 : homeY
            z: leaving ? -1 : 0
            Behavior on x { enabled: Motion.on; Spring { kind: card.leaving ? Motion.retreat : Motion.panel } }
            Behavior on y { enabled: Motion.on; Spring { kind: card.leaving ? Motion.retreat : Motion.panel } }

            onHeightChanged: root.heights = Object.assign({}, root.heights, { [note.id]: height })
            Component.onCompleted: Qt.callLater(() => ready = true)
            Accessible.role: Accessible.Notification
            Accessible.name: note.app + ": " + note.title

            Timer { interval: Config.alerts.seconds * 1000; running: !card.leaving && !hover.hovered && !(card.note.stays ?? card.note.critical); onTriggered: Notes.over(card.note) }
            HoverHandler { id: hover }
            Hot {
                anchors.fill: parent
                radius: card.radius
                activeFocusOnTab: false
                label: card.note.title
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onAct: Notes.open(card.note)
                onClicked: mouse => { if (mouse.button !== Qt.LeftButton) Notes.dismiss(card.note); }
            }

            Sender { x: 14; y: 14; note: card.note; size: 38 }
            Column {
                id: text
                x: 64; y: 13
                width: parent.width - x - 16
                spacing: 2
                Item {
                    width: parent.width
                    height: 17
                    Txt { width: parent.width - 26; height: parent.height; text: card.note.app; size: 11.5; color: card.note.critical ? Theme.bad : Theme.dim }
                    IconButton { anchors { right: parent.right; rightMargin: -6; verticalCenter: parent.verticalCenter } width: 26; height: 26; icon: "close"; size: 15; label: "Dismiss"; opacity: hover.hovered ? 1 : 0; onAct: Notes.dismiss(card.note) }
                }
                Txt { width: parent.width; visible: text; text: card.note.title; size: 13.5; strong: true }
                Txt { width: parent.width; visible: text; text: card.note.body; size: 12.5; color: Theme.dim; wrapMode: Text.Wrap; maximumLineCount: 4 }
                Flow {
                    readonly property var actions: (card.note.ref?.actions ?? []).filter(a => a.identifier !== "default" && a.text).slice(0, 3)
                    readonly property bool code: Notes.code?.id === card.note.id
                    visible: actions.length > 0 || code
                    width: parent.width
                    topPadding: 7
                    spacing: 6
                    Btn { visible: parent.code; height: 28; kind: "primary"; icon: Notes.code?.copied ? "check" : "content_copy"; text: Notes.code?.code ?? ""; onAct: Notes.copyCode() }
                    Repeater {
                        model: parent.actions
                        Btn { required property var modelData; height: 28; text: modelData.text; onAct: { modelData.invoke(); Notes.dismiss(card.note); } }
                    }
                }
            }
        }
    }
}
