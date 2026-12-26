import QtQuick
import qs.components
import qs.services
import "../logic/words.js" as Words

// What the pill shows at rest. Every kind has a width of its own; the island springs from one to the next.
Hot {
    id: root

    property var bar
    property string key
    readonly property string kind: Pill.kind

    label: kind === "toast" ? Notes.toast.app + ": " + Notes.toast.title : kind === "media" ? Media.title : "Home"
    implicitWidth: view.implicitWidth
    implicitHeight: kind === "toast" ? 62 : 46
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onAct: {
        if (kind === "toast") Notes.open(Notes.toast);
        else if (kind === "code") Notes.copyCode();
        else if (kind === "shot") Ui.toggle("shot", bar.screen.name);
        else Ui.toggle(kind === "next" ? "calendar" : "home", bar.screen.name);
    }
    onClicked: mouse => { if (mouse.button === Qt.MiddleButton && Media.player) Media.player.togglePlaying(); }
    onContainsMouseChanged: { Pill.hovered = containsMouse; Notes.held = containsMouse && kind === "toast"; }

    // Files dropped here wait in the stash.
    DropArea {
        id: drop
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: event => { if (event.hasUrls) { Stash.addFiles(event.urls); event.accept(Qt.CopyAction); Notes.tell("Kept in the stash", event.urls.length === 1 ? Stash.base(decodeURIComponent(String(event.urls[0]))) : event.urls.length + " files", "inventory_2"); } }
    }
    Rectangle { anchors.fill: parent; radius: height / 2; color: Theme.fade(Theme.accent, 0.25); visible: drop.containsDrag }

    Loader {
        id: view
        height: parent.height
        anchors.horizontalCenter: parent.horizontalCenter
        sourceComponent: ({ toast: toast, volume: level, brightness: level, code: code, shot: shot, timer: timer, media: media, next: next })[root.kind] ?? idle
        onLoaded: if (Motion.on) appear.restart()
        NumberAnimation { id: appear; target: view; property: "opacity"; from: 0; to: 1; duration: Motion.time(180) }
    }

    component Line: Row { height: view.height; spacing: 10; leftPadding: 16; rightPadding: 18 }

    Component {
        id: idle
        Line {
            Rectangle { width: 7; height: 7; radius: 3.5; color: Theme.accent; anchors.verticalCenter: parent.verticalCenter }
            Txt { text: Clock.greeting; size: 13.5; strong: true; height: parent.height }
        }
    }
    Component {
        id: media
        Line {
            leftPadding: 8
            Photo { id: cover; anchors.verticalCenter: parent.verticalCenter; width: 30; height: 30; radius: 9; source: Media.cover; Icon { anchors.centerIn: parent; visible: cover.status !== Image.Ready; name: "music_note"; size: 17; color: Theme.dim } }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(210, Math.max(60, Math.ceil(name.natural), Math.ceil(by.implicitWidth)))
                Rolling { id: name; width: parent.width; text: Media.title }
                Txt { id: by; width: parent.width; text: Media.artist; size: 11.5; color: Theme.dim }
            }
            Wave { anchors.verticalCenter: parent.verticalCenter }
        }
    }
    Component {
        id: timer
        Line {
            leftPadding: 10
            rightPadding: 8
            Ring {
                anchors.verticalCenter: parent.verticalCenter
                width: 27; height: 27; line: 3
                value: Timers.left / Math.max(1, Timers.total)
                Icon { anchors.centerIn: parent; name: Timers.focus ? "target" : "timer"; size: 14; color: Theme.dim }
            }
            Txt { text: Words.countdown(Math.ceil(Timers.left)); size: 15; strong: true; height: parent.height }
            Txt { text: Timers.paused ? "Paused" : Timers.focus ? "Focus" : "Timer"; size: 12.5; color: Theme.dim; height: parent.height }
            IconButton { anchors.verticalCenter: parent.verticalCenter; width: 30; height: 30; icon: Timers.paused ? "play_arrow" : "pause"; filled: true; label: Timers.paused ? "Resume" : "Pause"; onAct: Timers.pause() }
        }
    }
    Component {
        id: next
        Line {
            Icon { name: "event"; size: 18; color: Theme.accent; height: parent.height }
            Txt { text: Agenda.next?.title ?? ""; strong: true; width: Math.min(210, implicitWidth); height: parent.height }
            Txt {
                readonly property int away: (Agenda.next?.minutes ?? 0) - Clock.now.getHours() * 60 - Clock.now.getMinutes()
                text: away > 0 ? "in " + away + " min" : "now"; size: 12.5; color: Theme.dim; height: parent.height
            }
        }
    }
    Component {
        id: level
        Line {
            readonly property bool sound: Pill.kind === "volume"
            readonly property real value: sound ? (Audio.muted ? 0 : Audio.volume) : Display.level
            Icon { name: parent.sound ? Audio.icon : "light_mode"; size: 19; height: parent.height }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 130; height: 6; radius: 3; color: Theme.track
                Rectangle { width: parent.width * Math.min(1, parent.parent.value); height: 6; radius: 3; color: Theme.accent; Behavior on width { enabled: Motion.on; Spring { kind: Motion.feedback } } }
            }
            Txt { text: Math.round(parent.value * 100) + "%"; strong: true; width: 38; height: parent.height }
        }
    }
    Component {
        id: code
        Line {
            Icon { name: "key"; size: 17; color: Theme.dim; height: parent.height }
            Txt { text: Words.spaced(Notes.code?.code ?? ""); size: 16; strong: true; height: parent.height }
            Icon { name: Notes.code?.copied ? "check" : "content_copy"; size: 16; color: Notes.code?.copied ? Theme.good : Theme.dim; height: parent.height }
        }
    }
    Component {
        id: shot
        Line {
            leftPadding: 6
            Shot { anchors.verticalCenter: parent.verticalCenter; item: Stash.shot; height: 34; width: Math.min(64, Math.max(34, 34 * (Stash.shot?.w ?? 1) / Math.max(1, Stash.shot?.h ?? 1))); radius: 10 }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Txt { text: "Screenshot"; strong: true }
                Txt { text: "Drag it anywhere"; size: 11.5; color: Theme.dim }
            }
        }
    }
    Component {
        id: toast
        Line {
            spacing: 12
            rightPadding: 12
            Sender { anchors.verticalCenter: parent.verticalCenter; note: Notes.toast; size: 34 }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(330, Math.max(150, head.implicitWidth, body.implicitWidth))
                Txt { id: head; width: parent.width; text: Notes.toast?.title || (Notes.toast?.app ?? ""); size: 13.5; strong: true }
                Txt { id: body; width: parent.width; text: (Notes.toast?.body || (Notes.toast?.app ?? "")).replace(/\n+/g, " \u00b7 "); size: 12.5; color: Theme.dim }
            }
            IconButton { anchors.verticalCenter: parent.verticalCenter; width: 28; height: 28; icon: "close"; size: 16; label: "Dismiss"; onAct: Notes.dismiss(Notes.toast) }
        }
    }
}
