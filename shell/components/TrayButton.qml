import Quickshell.Widgets
import QtQuick
import qs.config
import qs.services

Hot {
    id: root

    required property var item
    property bool tinted: false
    signal asked                // for its menu

    width: 32
    height: 32
    radius: 11
    label: item.tooltipTitle || item.title || item.id
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onAct: item.onlyMenu ? asked() : item.activate()
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton && item.hasMenu) asked();
        else if (mouse.button === Qt.MiddleButton) item.secondaryActivate();
    }
    onWheel: wheel => item.scroll(wheel.angleDelta.y / 120, false)

    IconImage {
        anchors.centerIn: parent
        implicitSize: 17
        layer.enabled: root.tinted && Config.look.tintIcons
        layer.effect: Accented {}
        source: Apps.trayIcon(root.item)
    }
}
