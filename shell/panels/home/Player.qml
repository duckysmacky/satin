import Quickshell.Services.Mpris
import QtQuick
import qs.components
import qs.services
import "../../logic/words.js" as Words

Card {
    id: root

    readonly property var player: Media.player

    height: 116
    Component.onCompleted: Media.watchers++
    Component.onDestruction: Media.watchers--

    Photo {
        id: cover
        x: 12; y: 12
        width: 92; height: 92
        radius: 13
        source: Media.cover
        Icon { anchors.centerIn: parent; visible: cover.status !== Image.Ready; name: "music_note"; size: 34; color: Theme.faint }
    }
    Rolling { x: 118; y: 12; width: parent.width - x - 48; text: Media.title; size: 14.5 }
    Txt { x: 118; y: 32; width: parent.width - x - 48; text: Media.artist; size: 12.5; color: Theme.dim }
    IconButton {
        anchors { right: parent.right; rightMargin: 10 }
        y: 10
        visible: Media.players.length > 1
        icon: "swap_horiz"
        label: "Another player, now " + (root.player?.identity ?? "")
        onAct: Media.other()
    }
    Row {
        anchors.horizontalCenter: line.horizontalCenter
        y: 48
        spacing: 4
        IconButton { width: 34; height: 34; visible: root.player?.shuffleSupported ?? false; icon: "shuffle"; color: root.player?.shuffle ? Media.tint : Theme.dim; label: "Shuffle"; onAct: root.player.shuffle = !root.player.shuffle }
        IconButton { width: 34; height: 34; icon: "skip_previous"; filled: true; size: 21; color: Theme.text; enabled: root.player?.canGoPrevious ?? false; opacity: enabled ? 1 : 0.35; label: "Previous"; onAct: root.player.previous() }
        Hot {
            width: 34; height: 34
            label: Media.playing ? "Pause" : "Play"
            onAct: root.player.togglePlaying()
            Rectangle { anchors.fill: parent; radius: 17; color: Media.tint; z: -1 }
            Icon { anchors.centerIn: parent; name: Media.playing ? "pause" : "play_arrow"; filled: true; size: 20; color: Theme.onAccent }
        }
        IconButton { width: 34; height: 34; icon: "skip_next"; filled: true; size: 21; color: Theme.text; enabled: root.player?.canGoNext ?? false; opacity: enabled ? 1 : 0.35; label: "Next"; onAct: root.player.next() }
        IconButton {
            readonly property int mode: root.player?.loopState ?? 0
            width: 34; height: 34
            visible: root.player?.loopSupported ?? false
            icon: mode === MprisLoopState.Track ? "repeat_one" : "repeat"
            color: mode === MprisLoopState.None ? Theme.dim : Media.tint
            label: "Repeat"
            onAct: root.player.loopState = mode === MprisLoopState.None ? MprisLoopState.Playlist : mode === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
        }
    }
    Item {
        id: line
        x: 118; y: 84
        width: parent.width - x - 14
        height: 22
        readonly property real part: Media.length > 0 ? Math.min(1, Media.position / Media.length) : 0
        Txt { id: past; text: Words.countdown(Media.position); size: 11; color: Theme.dim; width: 38; height: parent.height }
        Txt { id: whole; anchors.right: parent.right; text: Media.length > 0 ? Words.countdown(Media.length) : ""; size: 11; color: Theme.dim; width: 38; horizontalAlignment: Text.AlignRight; height: parent.height }
        Rectangle {
            id: track
            anchors { left: past.right; right: whole.left; margins: 6; verticalCenter: parent.verticalCenter }
            height: seek.containsMouse ? 6 : 4
            radius: height / 2
            color: Theme.track
            Behavior on height { NumberAnimation { duration: Motion.time(90) } }
            Rectangle { width: parent.width * line.part; height: parent.height; radius: height / 2; color: Media.tint }
            MouseArea {
                id: seek
                anchors { fill: parent; margins: -8 }
                hoverEnabled: true
                enabled: root.player?.canSeek ?? false
                onClicked: mouse => Media.seek(Math.min(1, Math.max(0, (mouse.x - 8) / track.width)))
            }
        }
    }
}
