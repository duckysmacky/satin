import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

Page {
    Line { title: "Your name"; of: Config.general; key: "name"; hint: Quickshell.env("USER") }
    Check { title: "24 hour clock"; of: Config.general; key: "clock24" }
    Check { title: "Weeks start on Monday"; of: Config.general; key: "mondayFirst" }
    Range { title: "Night light"; sub: "Lower is warmer"; of: Config.night; key: "temperature"; from: 2000; to: 6000; step: 100; unit: " K" }

    Section { text: "Satin" }
    Option { title: "Settings file"; sub: Config.dir + "/config.json"; Btn { text: "Open"; onAct: { Ui.close(); Apps.url(Config.dir + "/config.json"); } } }
    Note { text: "Free software under the GPL-3.0. The design follows Smooth by fursonek, a shell for Windows." }
}
