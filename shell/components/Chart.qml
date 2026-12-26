import QtQuick
import QtQuick.Shapes
import qs.services

// A row of values from 0 to 1.
Shape {
    id: root

    property var values: []
    property color color: Theme.accent
    property real line: 1.6

    readonly property var points: values.map((v, i) => Qt.point(line + i * (width - 2 * line) / Math.max(1, values.length - 1), line + (1 - Math.min(1, v)) * (height - 2 * line)))
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeWidth: root.line
        strokeColor: root.color
        fillColor: "transparent"
        joinStyle: ShapePath.RoundJoin
        capStyle: ShapePath.RoundCap
        PathPolyline { path: root.points }
    }
    ShapePath {
        strokeWidth: -1
        fillColor: Theme.fade(root.color, 0.16)
        PathPolyline { path: root.points.length ? [Qt.point(root.points[0].x, root.height), ...root.points, Qt.point(root.points[root.points.length - 1].x, root.height)] : [] }
    }
}
