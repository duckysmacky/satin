import QtQuick
import qs.components
import qs.config
import qs.services

Page {
    id: root

    Check { title: "Quiet"; sub: "Only urgent ones are shown, the rest waits in the home panel"; of: Config.alerts; key: "quiet" }
    Check { title: "Show in the pill"; of: Config.alerts; key: "inPill" }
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
