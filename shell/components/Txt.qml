import QtQuick
import qs.services

Text {
    property real size: 13
    property bool strong: false

    color: Theme.text
    font.family: strong ? Theme.bold : Theme.font
    font.weight: strong ? 600 : 400
    font.pixelSize: size
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
