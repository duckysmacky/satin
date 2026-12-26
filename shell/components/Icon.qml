import QtQuick
import qs.services

// A Material Symbol by its name.
Text {
    property string name
    property real size: 16
    property bool filled: false

    text: name
    color: Theme.text
    font.family: Theme.icons
    font.pixelSize: size
    font.variableAxes: ({ FILL: filled ? 1 : 0, wght: 380, opsz: Math.min(48, Math.max(20, size)) })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
    Accessible.ignored: true
}
