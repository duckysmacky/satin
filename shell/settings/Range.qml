import QtQuick
import qs.components
import qs.services

// A number between two others. `value` and `onPicked` can be replaced when it does not simply live in `of[key]`.
Option {
    id: root

    property var of: null
    property string key
    property real from: 0
    property real to: 1
    property real step: 0.01
    property string unit
    property real value: of ? of[key] : 0
    signal picked(real value)
    onPicked: v => { if (of) of[key] = v; }

    Row {
        spacing: 12
        Txt { width: 62; height: 24; horizontalAlignment: Text.AlignRight; color: Theme.dim; text: Number(root.value.toFixed(root.step >= 1 ? 0 : root.step >= 0.1 ? 1 : 2)) + root.unit }
        Slide {
            width: 210; height: 24
            label: root.title
            value: (root.value - root.from) / (root.to - root.from)
            onMoved: v => root.picked(Number((Math.round((root.from + v * (root.to - root.from)) / root.step) * root.step).toFixed(4)))
        }
    }
}
