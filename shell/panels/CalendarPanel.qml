import QtQuick
import qs.components
import qs.services

FocusScope {
    id: root

    property var screen

    implicitWidth: 396
    implicitHeight: column.implicitHeight + 36

    Column {
        id: column
        x: 18; y: 18
        width: root.width - 36
        spacing: 12

        Column {
            Txt { text: Clock.time; size: 34; strong: true }
            Txt { text: Qt.formatDate(Clock.now, "dddd, d MMMM"); size: 12.5; color: Theme.dim }
        }
        Month { width: parent.width }
    }
}
