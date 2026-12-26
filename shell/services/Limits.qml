pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config
import "../logic/usage.js" as Usage

Singleton {
    id: root

    property var accounts: []     // see scripts/limits.py
    property real now: Date.now() / 1000
    readonly property var shown: accounts.filter(a => !Config.ai.hidden.includes(a.id))
    readonly property var mains: shown.map(a => ({ name: a.name, maker: a.maker, limit: Usage.main(a.windows, now) })).filter(m => m.limit)
    readonly property bool left: Config.ai.count === "left"

    // What to show for a limit of which `used` per cent are gone, 0-1.
    function part(used) { return left ? 1 - used / 100 : used / 100; }
    function load() { read.running = true; }
    Connections { target: Config.ai; function onOnlineChanged() { root.load(); } }

    Process {
        id: read
        command: ["python3", Config.scripts + "/limits.py", ...(Config.ai.online ? ["online"] : [])]
        environment: ({ SATIN_STATE: Config.state })
        stdout: StdioCollector {
            onStreamFinished: {
                root.now = Date.now() / 1000;
                try { root.accounts = JSON.parse(text); } catch (e) { console.warn("limits.py:", e); }
            }
        }
    }
    Timer { interval: 180000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.load() }
}
