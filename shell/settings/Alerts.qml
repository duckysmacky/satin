import QtQuick
import qs.components
import qs.config
import qs.services

Page {
    id: root

    Check { title: "Quiet"; sub: "Only urgent ones are shown, the rest waits in the home panel"; of: Config.alerts; key: "quiet" }
    Choice {
        title: "Where they appear"
        wide: true
        room: width - 32
        of: Config.alerts
        key: "place"
        choices: [{ key: "pill", name: "Pill" }, { key: "top", name: "Top" }, { key: "top-left", name: "Top left" }, { key: "top-right", name: "Top right" }, { key: "bottom-left", name: "Low left" }, { key: "bottom-right", name: "Low right" }, { key: "off", name: "Nowhere" }]
    }
    Option {
        title: "Try it"
        sub: "Shows one that is not kept"
        Btn {
            text: "Show"
            enabled: Config.alerts.place !== "off"
            opacity: enabled ? 1 : 0.45
            onAct: {
                Notes.tell("This is a notification", "It stays for " + Config.alerts.seconds + " seconds.", "notifications");
                if (Config.alerts.sound) Notes.playSound();
            }
        }
    }
    Range { title: "Stay for"; of: Config.alerts; key: "seconds"; from: 2; to: 20; step: 1; unit: " s" }
    Check { title: "Login codes"; sub: "Offers to copy codes found in notifications"; of: Config.alerts; key: "codes" }
    Check { title: "Screenshots"; sub: "Wait in the pill for a moment, to be dragged or edited"; of: Config.alerts; key: "shots" }
    Check { visible: Power.battery !== null; title: "Low battery"; sub: "Warns at 20, 15, 10, 5 and 1%, from 10% down also when quiet"; of: Config.alerts; key: "battery" }
    Check { visible: Power.battery !== null && Config.alerts.battery; title: "Keep battery warnings"; sub: "Until dismissed or plugged in, instead of for a few seconds"; of: Config.alerts; key: "batteryStays" }

    Section { text: "Sound" }
    Check { title: "Play a sound"; sub: "Quiet mode, muted apps and keyboard layout changes stay silent"; of: Config.alerts; key: "sound" }
    Option {
        title: "Tone"
        wide: true
        enabled: Config.alerts.sound
        opacity: enabled ? 1 : 0.45
        Flow {
            width: parent?.width ?? 0
            spacing: 6
            Repeater {
                model: Notes.sounds
                Btn {
                    required property var modelData
                    kind: Config.alerts.soundName === modelData.key ? "primary" : "normal"
                    text: modelData.name
                    onAct: {
                        Config.alerts.soundName = modelData.key;
                        Notes.playSound(modelData.key);
                    }
                }
            }
        }
    }
    Range {
        title: "Volume"
        enabled: Config.alerts.sound
        opacity: enabled ? 1 : 0.45
        from: 5; to: 100; step: 5; unit: "%"
        value: Math.round(Config.alerts.soundVolume * 100)
        onPicked: v => Config.alerts.soundVolume = v / 100
    }
    Option {
        title: "Preview"
        sub: "Plays the chosen sound"
        enabled: Config.alerts.sound
        opacity: enabled ? 1 : 0.45
        Btn { icon: "volume_up"; text: "Play"; onAct: Notes.playSound() }
    }

    Section { visible: Config.alerts.muted.length > 0; text: "Muted apps" }
    Note { visible: !Config.alerts.muted.length; text: "Right click on a notification in the home panel mutes its app." }
    Repeater {
        model: Config.alerts.muted
        Option { id: app; required property string modelData; title: modelData; Btn { text: "Unmute"; onAct: Notes.mute(app.modelData) } }
    }
}
