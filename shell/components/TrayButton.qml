import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config
import qs.services

Hot {
    id: root

    required property var item
    property bool tinted: false

    width: 32
    height: 32
    radius: 11
    label: item.tooltipTitle || item.title || item.id
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onAct: item.onlyMenu ? menu.open() : item.activate()
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton && item.hasMenu) menu.open();
        else if (mouse.button === Qt.MiddleButton) item.secondaryActivate();
    }
    onWheel: wheel => item.scroll(wheel.angleDelta.y / 120, false)

    IconImage {
        anchors.centerIn: parent
        implicitSize: 17
        layer.enabled: root.tinted && Config.look.tintIcons
        layer.effect: Accented {}
        // Some programs give a folder along with the name of the icon.
        source: root.item.icon.includes("?path=") ? "file://" + root.item.icon.replace(/^.*\?path=/, "") + "/" + root.item.icon.replace(/^image:\/\/icon\//, "").replace(/\?path=.*$/, "") : root.item.icon
    }
    QsMenuAnchor {
        id: menu
        menu: root.item.menu
        anchor { item: root; edges: Edges.Top; gravity: Edges.Top }
    }
}
