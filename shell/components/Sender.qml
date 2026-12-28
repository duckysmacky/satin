import QtQuick
import qs.services

// Who a notification is from: their picture with the app in the corner, or just the app.
Item {
    id: root

    property var note
    property real size: 34
    readonly property string app: Apps.icon(note?.icon) || Apps.icon(note?.app)
    readonly property color swatch: /^#[0-9a-f]{6}$/i.test(note?.body ?? "") ? note.body : "transparent"

    implicitWidth: size
    implicitHeight: size

    Rectangle { anchors.fill: parent; visible: root.swatch.a > 0; radius: height * 0.3; color: root.swatch; border { width: 1; color: Theme.line } }
    Icon { anchors.centerIn: parent; visible: !!root.note?.glyph && root.swatch.a === 0; name: root.note?.glyph ?? ""; size: root.size * 0.66; color: root.note?.critical ? Theme.bad : Theme.accent }
    Photo { anchors.fill: parent; visible: !!root.note?.image; radius: height * 0.3; source: root.note?.image ?? "" }
    Picture {
        visible: !root.note?.glyph && (!root.note?.image || root.app)
        size: root.note?.image ? root.size * 0.5 : root.size - 2
        x: root.note?.image ? root.size - size + 3 : 1
        y: x
        source: root.app
        name: root.note?.app ?? ""
    }
}
