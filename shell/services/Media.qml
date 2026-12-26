pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import qs.config
import "../logic/color.js" as Color

Singleton {
    id: root

    property var chosen: null
    property var latest: null
    readonly property var players: Mpris.players.values.filter(p => !p.dbusName.includes("playerctld") && p.trackTitle)
    readonly property var player: players.includes(chosen) ? chosen : players.find(p => p.isPlaying) ?? (players.includes(latest) ? latest : players[0]) ?? null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist || player?.identity || ""
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property real position: player?.position ?? 0
    readonly property color tint: {
        const c = Config.look.albumColour ? Color.accent(quantizer.colors) : null;
        return c ? Theme.readable(c) : Theme.accent;
    }
    readonly property color onTint: Theme.on(tint)

    property string cover: ""
    property var bars: [0, 0, 0, 0, 0]
    property int watchers: 0      // panels that show the position

    readonly property string art: player?.trackArtUrl ?? ""
    onArtChanged: fetch()
    onPlayerChanged: Qt.callLater(() => { if (player) latest = player; })

    function fetch() {
        if (!/^https?:/.test(art)) { cover = art; return; }
        const file = Quickshell.cachePath("cover-" + Qt.md5(art));
        download.target = file;
        download.exec(["sh", "-c", "[ -s \"$1\" ] || curl -sfL --max-time 15 --max-filesize 8000000 -o \"$1\" -- \"$2\"", "_", file, art]);
    }
    function other() { chosen = players[(players.indexOf(player) + 1) % players.length]; }
    function seek(part) { if (player?.canSeek) player.position = part * length; }

    Process {
        id: download
        property string target
        onExited: code => root.cover = code === 0 ? "file://" + target : ""
    }
    // Players do not announce every second.
    Timer {
        interval: 500; repeat: true
        running: root.playing && root.watchers > 0
        onTriggered: root.player.positionChanged()
    }
    ColorQuantizer {
        id: quantizer
        source: root.cover
        depth: 4
        rescaleSize: 48
    }
    Process {
        running: root.playing && Pill.kind === "media"
        command: ["cava", "-p", Config.scripts + "/cava.conf"]
        stdout: SplitParser {
            onRead: line => {
                const v = line.split(";").slice(0, 5).map(n => Number(n) / 100);
                // Silence comes as an endless row of zeros, which needs no repaint.
                if (v.length === 5 && v.some((x, i) => x !== root.bars[i])) root.bars = v;
            }
        }
        onRunningChanged: if (!running) root.bars = [0, 0, 0, 0, 0]
    }
}
