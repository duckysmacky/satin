pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property list<PwNode> sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property list<PwNode> streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink)
    readonly property bool headphones: /head(phone|set)|bluez/i.test((sink?.name ?? "") + (sink?.description ?? "") + (sink?.properties["device.icon-name"] ?? ""))
    readonly property string icon: glyph(volume, muted)

    signal changed

    // Nothing counts as a change until the first values are in.
    property bool settled: false
    onVolumeChanged: if (settled) changed()
    onMutedChanged: if (settled) changed()
    onSinkChanged: { settled = false; settle.restart(); }

    function glyph(v, mute) { return mute ? "volume_off" : v <= 0.005 ? "volume_mute" : v < 0.5 ? "volume_down" : "volume_up"; }
    function name(node) { return node?.description || node?.nickname || node?.name || "No output"; }
    function set(v) { setOf(sink, v); }
    function setOf(node, v) {
        if (!node?.audio) return;
        node.audio.muted = false;
        node.audio.volume = Math.min(Math.max(v, 0), 1);
    }
    function mute() { if (sink?.audio) sink.audio.muted = !sink.audio.muted; }
    function use(node) { Pipewire.preferredDefaultAudioSink = node; }

    Timer { id: settle; interval: 800; running: true; onTriggered: root.settled = true }
    PwObjectTracker { objects: [root.sink, root.source, ...root.sinks, ...root.streams] }
}
