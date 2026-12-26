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
    Option { title: "Try it"; sub: "Shows one that is not kept"; Btn { text: "Show"; enabled: Config.alerts.place !== "off"; opacity: enabled ? 1 : 0.45; onAct: Notes.tell("This is a notification", "It stays for " + Config.alerts.seconds + " seconds.", "notifications") } }
    Range { title: "Stay for"; of: Config.alerts; key: "seconds"; from: 2; to: 20; step: 1; unit: " s" }
    Check { title: "Login codes"; sub: "Offers to copy codes found in notifications"; of: Config.alerts; key: "codes" }
    Check { title: "Screenshots"; sub: "Wait in the pill for a moment, to be dragged or edited"; of: Config.alerts; key: "shots" }

    Section { visible: Config.alerts.muted.length > 0; text: "Muted apps" }
    Note { visible: !Config.alerts.muted.length; text: "Right click on a notification in the home panel mutes its app." }
    Repeater {
        model: Config.alerts.muted
        Option { id: app; required property string modelData; title: modelData; Btn { text: "Unmute"; onAct: Notes.mute(app.modelData) } }
    }
}
