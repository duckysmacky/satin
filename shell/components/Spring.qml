import QtQuick
import qs.services

// Qt advances its springs in steps of 16 ms and wants the constants per step.
SpringAnimation {
    property var kind: Motion.follow

    readonly property real step: 0.016
    readonly property real omega: kind[0] * Motion.pace
    readonly property real zeta: Motion.springy ? kind[1] : 1

    spring: omega * omega * step
    damping: 2 * zeta * omega * step
    epsilon: 0.1
}
