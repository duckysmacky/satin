import QtQuick
import qs.config
import "../logic/search.js" as Find

Page {
    Choice { title: "Search engine"; of: Config.search; key: "engine"; choices: Object.keys(Find.ENGINES).map(k => ({ key: k, name: Find.web(k, "").name })) }
    Check { title: "Find files"; sub: "In your home folder, on this computer only"; of: Config.search; key: "files" }
    Check { title: "Recent files in Start"; of: Config.search; key: "recent" }
    Check { title: "Button for all apps"; of: Config.search; key: "allApps" }
}
