import QtQuick
import qs.components
import qs.services

FocusScope {
    id: root

    property var screen
    readonly property var pages: [
        { key: "Look", name: "Appearance", icon: "palette", words: "theme dark light glass accent colour color font animation motion speed tint icons windows transparency transparent opacity see-through" },
        { key: "Blur", name: "Blur", icon: "blur_on", words: "blur glass kawase frost acrylic haze aurora drops noise contrast vibrancy passes" },
        { key: "Wallpaper", name: "Wallpaper", icon: "wallpaper", words: "wallpaper background picture folder" },
        { key: "Monitors", name: "Displays", icon: "monitor", words: "displays monitors screens resolution refresh rate scale rotation mirror arrangement" },
        { key: "Bar", name: "Bar", icon: "dock_to_bottom", words: "bar islands position edge monitor screen hide icons preview order apps workspaces left right centre side" },
        { key: "QuickPage", name: "Quick settings", icon: "toggle_on", words: "quick settings tiles wifi bluetooth volume brightness tray battery" },
        { key: "HomePage", name: "Home panel", icon: "home", words: "home panel player timer focus stash to-do" },
        { key: "Find", name: "Start and search", icon: "search", words: "start search engine files recent web apps" },
        { key: "Alerts", name: "Notifications", icon: "notifications", words: "notifications quiet do not disturb codes screenshots muted corner top pill popup sound sounds tone chime bell volume audio preview" },
        { key: "Feeds", name: "Weather and feeds", icon: "partly_cloudy_day", words: "weather town city fahrenheit github clipboard" },
        { key: "AiLimits", name: "AI limits", icon: "data_usage", words: "ai limits claude codex antigravity copilot gemini usage logos icons" },
        { key: "Keys", name: "Shortcuts", icon: "keyboard", words: "shortcuts keys keyboard binds" },
        { key: "General", name: "General", icon: "tune", words: "name clock 24 week monday night light temperature about version game mode" },
    ]
    readonly property var shown: {
        const q = search.text.trim().toLowerCase();
        return q ? pages.filter(p => (p.name + " " + p.words).toLowerCase().includes(q)) : pages;
    }
    readonly property string page: (shown.find(p => p.key === Ui.page) ?? shown[0] ?? pages[0]).key

    implicitWidth: 900
    implicitHeight: 640

    Rectangle { width: 232; height: parent.height; radius: 26; color: Theme.card; topRightRadius: 0; bottomRightRadius: 0 }
    Column {
        x: 14; y: 18
        width: 204
        spacing: 3
        Field { id: search; width: parent.width; icon: "search"; hint: "Search settings"; input.focus: true; onAccepted: if (root.shown.length) Ui.page = root.shown[0].key }
        Item { width: 1; height: 9 }
        Repeater {
            model: root.shown
            Hot {
                id: tab
                required property var modelData
                readonly property bool on: modelData.key === root.page
                width: 204
                height: 38
                radius: 12
                label: modelData.name
                Accessible.role: Accessible.PageTab
                onAct: Ui.page = modelData.key
                Rectangle { anchors.fill: parent; radius: 12; z: -1; color: Theme.raised; visible: tab.on }
                Icon { x: 11; width: 20; height: parent.height; name: tab.modelData.icon; size: 18; filled: tab.on; color: tab.on ? Theme.accent : Theme.dim }
                Txt { x: 42; height: parent.height; width: parent.width - 50; text: tab.modelData.name; strong: tab.on; color: tab.on ? Theme.text : Theme.dim }
            }
        }
    }
    Heading {
        x: 256; y: 14
        width: root.width - x - 18
        title: root.pages.find(p => p.key === root.page).name
        IconButton { width: 34; height: 34; icon: "close"; label: "Close"; onAct: Ui.close() }
    }
    Scroll {
        id: scroll
        x: 256; y: 62
        width: root.width - x - 18
        height: root.height - y - 14
        Loader { width: scroll.width - 8; source: root.page + ".qml"; onLoaded: scroll.contentY = 0 }
    }
    readonly property Item keyboard: Window.activeFocusItem
    onKeyboardChanged: {
        for (let i = keyboard; i; i = i.parent) if (i === scroll) return scroll.reveal(keyboard);
    }
}
