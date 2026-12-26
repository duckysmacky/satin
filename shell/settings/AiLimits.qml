import QtQuick
import qs.components
import qs.config
import qs.services

Page {
    id: root

    Choice { title: "Count"; of: Config.ai; key: "count"; choices: [{ key: "left", name: "What is left" }, { key: "used", name: "What is used" }]; room: 260 }
    Check { title: "Numbers on the bar"; of: Config.ai; key: "numbers" }

    Section { text: "Accounts" }
    Note { visible: !Limits.accounts.length; text: "None found. Codex and T3 Code leave their limits on this computer, and nothing is asked over the network." }
    Repeater {
        model: Limits.accounts
        Option {
            id: row
            required property var modelData
            title: modelData.name
            Hot { width: 42; height: 24; label: row.title; onAct: Config.ai.hidden = Config.toggled(Config.ai.hidden, row.modelData.id); Toggle { on: !Config.ai.hidden.includes(row.modelData.id) } }
        }
    }
}
