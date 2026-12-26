import QtQuick
import qs.components
import qs.config
import qs.services

Page {
    id: root

    Choice { title: "Count"; of: Config.ai; key: "count"; choices: [{ key: "left", name: "What is left" }, { key: "used", name: "What is used" }]; room: 260 }
    Check { title: "Numbers on the bar"; of: Config.ai; key: "numbers" }
    Check { title: "Logos on the bar"; of: Config.ai; key: "icons" }
    Check { title: "Logos in the panel"; of: Config.ai; key: "panelIcons" }

    Section { text: "Accounts" }
    Note { text: Limits.accounts.length ? "Asked every ten minutes. One that is off is left alone." : "None found. Claude, Codex, Antigravity and GitHub Copilot show up when claude, codex, agy or gh is signed in." }
    Repeater {
        model: Limits.accounts
        Option {
            id: row
            required property var modelData
            title: modelData.name
            Logo { parent: row; x: 16; anchors.verticalCenter: parent.verticalCenter; maker: row.modelData.maker; size: 18 }
            indent: 30
            Hot { width: 42; height: 24; label: row.title; onAct: Config.ai.hidden = Config.toggled(Config.ai.hidden, row.modelData.id); Toggle { on: !Config.ai.hidden.includes(row.modelData.id) } }
        }
    }
}
