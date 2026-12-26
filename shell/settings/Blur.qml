import QtQuick
import qs.components
import qs.config
import qs.services as S

Page {
    id: root

    readonly property var b: Config.blur
    readonly property var own: S.Blur.options[b.variant] ?? []

    Note { text: S.Blur.live ? "Hyprland has one blur for everything, so transparent windows look the same." : "The glass does not use this right now. Set \"Behind the glass\" to Live under Appearance." }
    Option {
        title: "Kind"
        wide: true
        Flow {
            width: parent?.width ?? 0
            spacing: 6
            Repeater {
                model: S.Blur.variants
                Btn {
                    required property string modelData
                    kind: root.b.variant === modelData ? "primary" : "normal"
                    text: (modelData[0].toUpperCase() + modelData.slice(1)).replace("_", " ")
                    onAct: root.b.variant = modelData
                }
            }
        }
    }
    Range { title: "Size"; of: root.b; key: "size"; from: 1; to: 20; step: 1 }
    Range { title: "Passes"; sub: "More is smoother and costs more"; of: root.b; key: "passes"; from: 1; to: 6; step: 1 }
    Range { title: "Noise"; of: root.b; key: "noise"; from: 0; to: 0.2; step: 0.002 }
    Range { title: "Contrast"; of: root.b; key: "contrast"; from: 0; to: 2; step: 0.05 }
    Range { title: "Brightness"; of: root.b; key: "brightness"; from: 0; to: 2; step: 0.05 }
    Range { title: "Vibrancy"; of: root.b; key: "vibrancy"; from: 0; to: 1; step: 0.05 }

    Section { visible: root.own.length > 0; text: "Only for this kind" }
    Repeater {
        model: root.own
        Range {
            required property var modelData
            title: modelData[1]
            from: modelData[2]
            to: modelData[3]
            step: modelData[3] > 20 ? 1 : 0.01
            value: S.Blur.option(root.b.variant, modelData)
            onPicked: v => S.Blur.setOption(root.b.variant, modelData[0], v)
        }
    }
    Btn {
        kind: "quiet"
        icon: "restart_alt"
        text: "Back to the defaults"
        onAct: Object.assign(root.b, { size: 7, passes: 3, noise: 0.012, contrast: 0.9, brightness: 1, vibrancy: 0.25, options: {} })
    }
}
