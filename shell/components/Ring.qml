import QtQuick
import QtQuick.Shapes
import qs.services

Shape {
    id: root

    property real value: 0
    property real line: 2.4
    property color color: Theme.accent
    property color track: Theme.track
    property real shown: 0

    implicitWidth: 24
    implicitHeight: 24
    preferredRendererType: Shape.CurveRenderer
    // Small steps come all the time and are not worth sixty frames a second.
    onValueChanged: {
        turn.stop();
        if (Motion.on && Math.abs(value - shown) > 0.04) turn.start();
        else shown = value;
    }
    NumberAnimation { id: turn; target: root; property: "shown"; to: root.value; duration: 300; easing.type: Easing.OutCubic }

    ShapePath {
        strokeWidth: root.line
        strokeColor: root.track
        fillColor: "transparent"
        PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: (root.width - root.line) / 2; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
    }
    ShapePath {
        strokeWidth: root.line
        strokeColor: root.shown > 0.003 ? root.color : "transparent"
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: (root.width - root.line) / 2; radiusY: radiusX; startAngle: -90; sweepAngle: 360 * Math.min(1, Math.max(0, root.shown)) }
    }
}
