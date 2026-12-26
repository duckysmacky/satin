pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// What awww shows. Satin only sets a wallpaper that was picked in its own settings.
Singleton {
    id: root

    property string path: ""
    property list<string> found: []
    readonly property string folder: Config.wallpaper.folder || Config.home + "/Pictures/Wallpapers"

    function look() { query.running = true; }
    function list() { files.running = true; }
    function pick(file) {
        Config.wallpaper.path = file;
        path = file;
        set.exec(["awww", "img", file, "--transition-type", "grow", "--transition-pos", "0.5,0.05", "--transition-duration", "1.2", "--transition-fps", "60"]);
    }

    Component.onCompleted: look()

    Process {
        id: query
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: {
                const shown = /image: (.+)$/m.exec(text)?.[1] ?? "";
                const wish = Config.wallpaper.path;
                if (wish && wish !== shown) root.pick(wish);
                else root.path = shown;
                if (!shown && again.tries-- > 0) again.start();
            }
        }
    }
    // At login the daemon may still be on its way.
    Timer { id: again; property int tries: 10; interval: 700; onTriggered: root.look() }
    Process { id: set }
    Process {
        id: files
        command: ["find", "-L", root.folder, "-maxdepth", "2", "-type", "f", "-regextype", "egrep", "-iregex", ".*\\.(png|jpe?g|webp)"]
        stdout: StdioCollector { onStreamFinished: root.found = text.split("\n").filter(f => f).sort() }
    }
}
