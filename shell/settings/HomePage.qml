import QtQuick
import qs.config

Page {
    Check { title: "Player"; of: Config.panel; key: "media" }
    Check { title: "Timer and focus"; of: Config.panel; key: "timer" }
    Check { title: "Notifications"; of: Config.panel; key: "notifications" }
    Check { title: "Stash"; of: Config.panel; key: "stash" }
    Check { title: "To-do"; of: Config.panel; key: "todo" }
    Check { title: "Calendar"; of: Config.panel; key: "calendar" }
    Range { title: "Length of a focus"; of: Config.panel; key: "focusMinutes"; from: 5; to: 120; step: 5; unit: " min" }
}
