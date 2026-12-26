import QtQuick.Effects
import qs.services

// Layer effect that gives a coloured icon the accent, light parts staying light.
MultiEffect {
    brightness: Theme.dark ? 0.12 : 0
    colorization: 1
    colorizationColor: Theme.accent
}
