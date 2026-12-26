import Quickshell
import QtQuick
import qs.config
import qs.services

// Glass with its shadow. The item is the glass itself; the shadow lies outside of it.
Item {
    id: root

    property real radius: 22
    property real shadow: Theme.dark ? 1 : 0.55
    property bool still: false    // over other glass: the blur behind the window knows nothing of that
    required property var screen
    property point origin         // of this item on the screen

    readonly property real reach: 34

    ShaderEffect {
        readonly property real radius: root.radius
        readonly property real reach: root.reach
        readonly property real shadow: root.shadow
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property vector2d origin: Qt.vector2d(root.origin.x - reach, root.origin.y - reach)
        readonly property vector2d screen: Qt.vector2d(root.screen?.width ?? 1, root.screen?.height ?? 1)
        readonly property real backdrop: small.status === Image.Ready && (Config.look.glass === "wallpaper" || root.still && Config.look.glass !== "solid") ? 1 : 0
        readonly property real saturation: Theme.dark ? 1.55 : 1.35
        readonly property color tintTop: root.still ? Theme.fade(Theme.tintTop, Math.min(1, Theme.strength + 0.2)) : Theme.tintTop
        readonly property color tintBottom: root.still ? Theme.fade(Theme.tintBottom, Math.min(1, Theme.strength + 0.24)) : Theme.tintBottom
        readonly property color rim: Theme.rim
        readonly property vector2d crop: {
            const own = small.implicitWidth / Math.max(1, small.implicitHeight), there = screen.x / screen.y;
            return own > there ? Qt.vector2d(there / own, 1) : Qt.vector2d(1, own / there);
        }
        readonly property var wallpaper: small

        x: -reach
        y: -reach
        width: root.width + 2 * reach
        height: root.height + 2 * reach
        fragmentShader: Qt.resolvedUrl("../shaders/glass.frag.qsb")
    }
    Image {
        id: small
        visible: false
        source: Wallpaper.path && Config.look.glass !== "solid" ? "file://" + Wallpaper.path : ""
        sourceSize.width: 40
        asynchronous: true
    }
}
