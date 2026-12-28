pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Everything the user can choose. Kept in ~/.config/satin/config.json, which may also be edited by hand.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: Quickshell.env("SATIN_CONFIG") || home + "/.config/satin"
    readonly property string state: Quickshell.env("SATIN_STATE") || home + "/.local/state/satin"
    readonly property string scripts: Quickshell.shellDir + "/scripts"
    property bool ready: false

    readonly property alias general: adapter.general
    readonly property alias look: adapter.look
    readonly property alias blur: adapter.blur
    readonly property alias bar: adapter.bar
    readonly property alias panel: adapter.home
    readonly property alias search: adapter.search
    readonly property alias alerts: adapter.alerts
    readonly property alias weather: adapter.weather
    readonly property alias feeds: adapter.feeds
    readonly property alias ai: adapter.ai
    readonly property alias night: adapter.night
    readonly property alias quick: adapter.quick
    readonly property alias game: adapter.game
    readonly property alias wallpaper: adapter.wallpaper

    // Lists have to be replaced as a whole for bindings and the file to notice.
    function toggled(list, item) {
        return list.includes(item) ? list.filter(x => x !== item) : [...list, item];
    }

    FileView {
        id: file

        path: root.dir + "/config.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            root.ready = true;
            if (error === FileViewError.FileNotFound) writeAdapter();
        }
        onAdapterUpdated: if (root.ready) save.restart()

        JsonAdapter {
            id: adapter

            property JsonObject general: JsonObject {
                property string name: ""
                property bool clock24: true
                property bool mondayFirst: true
            }
            property JsonObject look: JsonObject {
                property string theme: "dark"          // dark, light
                property string glass: "live"          // live, wallpaper, solid
                property real tint: 0.62               // 0.3 (clear) to 0.95 (nearly solid)
                property string accent: ""             // #rrggbb, empty follows the wallpaper
                property string font: ""               // empty picks the best one installed
                property string motion: "springy"      // springy, calm, off
                property string speed: "normal"        // relaxed, normal, snappy
                property bool tintIcons: false         // icons on the bar take the accent
                property bool seeThrough: false        // all windows, by as much as `windows` says
                property real windows: 0.8
                property bool albumColour: false
                property bool marquee: true
            }
            // How Hyprland blurs. It has one setting for all, so windows get the same.
            property JsonObject blur: JsonObject {
                property string variant: "kawase"
                property int size: 7
                property int passes: 3
                property real noise: 0.012
                property real contrast: 0.9
                property real brightness: 1.0
                property real vibrancy: 0.25
                property var options: ({})
            }
            property JsonObject bar: JsonObject {
                property string edge: "bottom"         // bottom, top
                property list<string> order: ["disk", "memory", "cpu", "workspaces", "status", "pill", "apps", "ai", "github"]
                property bool everyScreen: true
                property bool ownApps: false           // only the apps with a window on that screen
                property bool floating: false          // panels open beside the bar instead of growing out of it
                property bool autoHide: false
                property bool reserve: true
                property int iconSize: 24
                property bool magnify: true
                property bool previews: true
                property bool middleCloses: false
                property bool apps: true               // beside the Start button
                property var sides: ({})               // island -> "left" or "right", the others are in the middle
                property list<string> pins: []
                property list<string> startPins: []
            }
            property JsonObject home: JsonObject {
                property bool media: true
                property bool timer: true
                property bool stash: true
                property bool todo: true
                property bool notifications: true
                property int focusMinutes: 25
            }
            property JsonObject search: JsonObject {
                property string engine: "google"
                property bool files: true
                property bool recent: true
                property bool allApps: true
            }
            property JsonObject alerts: JsonObject {
                property bool quiet: false
                property string place: "pill"          // pill, top, top-left, top-right, bottom-left, bottom-right, off
                property int seconds: 6
                property bool codes: true
                property bool shots: true
                property bool battery: true
                property bool batteryStays: false
                property bool sound: true
                property string soundName: "message"
                property real soundVolume: 0.8
                property list<string> muted: []
            }
            property JsonObject weather: JsonObject {
                property string town: ""
                property real latitude: 0
                property real longitude: 0
                property bool fahrenheit: false
            }
            property JsonObject feeds: JsonObject {
                property string github: ""
                property bool clipboard: true
            }
            property JsonObject ai: JsonObject {
                property string count: "left"          // left, used
                property bool numbers: false
                property bool icons: true              // on the bar
                property bool panelIcons: true
                property list<string> hidden: []
            }
            property JsonObject quick: JsonObject {
                property list<string> tiles: ["quiet", "focus", "night", "dark", "shot", "record", "colour", "mute", "game", "windows", "bar", "power"]
                property bool wifi: true
                property bool bluetooth: true
                property bool volume: true
                property bool brightness: true
                property bool tray: true
                property bool battery: true
            }
            // What game mode does besides switching off Hyprland's effects.
            property JsonObject game: JsonObject {
                property bool quiet: true
                property bool performance: true
                property bool hideBar: false
            }
            property JsonObject night: JsonObject {
                property int temperature: 4000
            }
            property JsonObject wallpaper: JsonObject {
                property string path: ""               // empty leaves whatever is shown
                property string folder: ""             // empty is ~/Pictures/Wallpapers
            }
        }
    }

    Timer {
        id: save
        interval: 300
        onTriggered: file.writeAdapter()
    }
}
