pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property real cpu: 0
    property var history: Array(30).fill(0)
    property real memoryUsed: 0
    property real memoryTotal: 1
    property real swapUsed: 0
    property real swapTotal: 0
    property var disks: []       // [{ mount, total, used, free }]
    property var top: []         // [{ name, value }], only while `watched` says by what
    property string watched: ""  // "", "cpu", "memory"

    readonly property real memory: memoryUsed / memoryTotal
    property var last: [0, 0]

    onWatchedChanged: if (watched) { top = []; processes.running = true; }

    Timer {
        interval: 2000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
            if (root.watched) processes.running = true;
        }
    }
    Timer {
        interval: 60000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: df.running = true
    }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const n = text().split("\n", 1)[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = n.reduce((a, b) => a + b, 0), idle = n[3] + n[4];
            const passed = total - root.last[0];
            if (root.last[0] && passed > 0) {
                root.cpu = 1 - (idle - root.last[1]) / passed;
                root.history = [...root.history.slice(1), root.cpu];
            }
            root.last = [total, idle];
        }
    }
    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const all = text(), kb = key => Number(new RegExp("^" + key + ":\\s+(\\d+)", "m").exec(all)?.[1] ?? 0) * 1024;
            root.memoryTotal = kb("MemTotal") || 1;
            root.memoryUsed = root.memoryTotal - kb("MemAvailable");
            root.swapTotal = kb("SwapTotal");
            root.swapUsed = root.swapTotal - kb("SwapFree");
        }
    }
    Process {
        id: df
        command: ["df", "-B1", "--output=source,target,size,used,avail", "-x", "tmpfs", "-x", "devtmpfs", "-x", "efivarfs", "-x", "overlay"]
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = new Set();
                root.disks = text.trim().split("\n").slice(1).map(l => l.trim().split(/\s+/)).filter(f => {
                    // Subvolumes of one drive all have the same space.
                    const first = f.length === 5 && !seen.has(f[0]) && Number(f[2]) > 2e9;
                    seen.add(f[0]);
                    return first;
                }).map(f => ({ mount: f[1], total: Number(f[2]), used: Number(f[3]), free: Number(f[4]) }));
            }
        }
    }
    Process {
        id: processes
        command: ["ps", "-eo", root.watched === "cpu" ? "comm:32,pcpu" : "comm:32,rss", "--no-headers"]
        stdout: StdioCollector {
            onStreamFinished: {
                const sum = {};
                for (const l of text.split("\n")) {
                    const m = /^(.+?)\s+([\d.]+)$/.exec(l.trim());
                    if (m) sum[m[1]] = (sum[m[1]] ?? 0) + Number(m[2]);
                }
                const scale = root.watched === "cpu" ? 0.01 / cores.count : 1024;
                root.top = Object.entries(sum).sort((a, b) => b[1] - a[1]).slice(0, 6).map(e => ({ name: e[0], value: e[1] * scale }));
            }
        }
    }
    FileView {
        id: cores
        path: "/proc/cpuinfo"
        blockLoading: true
        readonly property int count: Math.max(1, (text().match(/^processor/gm) ?? []).length)
    }
}
