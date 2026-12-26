import QtQuick
import qs.components
import qs.services

Column {
    id: root

    spacing: 10

    Heading { width: parent.width; back: true; title: "Sound"; onReturned: Ui.page = "" }
    Slide { width: parent.width; icon: Audio.icon; label: "Volume"; value: Audio.muted ? 0 : Audio.volume; onMoved: v => Audio.set(v) }
    Txt { x: 4; text: "Output"; size: 12; color: Theme.dim }
    Column {
        width: parent.width
        Repeater {
            model: Audio.sinks
            Hot {
                id: row
                required property var modelData
                readonly property bool on: modelData === Audio.sink
                width: root.width
                height: 38
                radius: 12
                label: Audio.name(modelData)
                Accessible.role: Accessible.RadioButton
                onAct: Audio.use(modelData)
                Icon { x: 10; width: 20; height: parent.height; name: row.on ? "radio_button_checked" : "radio_button_unchecked"; size: 18; color: row.on ? Theme.accent : Theme.faint }
                Txt { x: 40; width: parent.width - 50; height: parent.height; text: Audio.name(row.modelData); strong: row.on }
            }
        }
    }
    Txt { x: 4; visible: Audio.source !== null; text: "Microphone"; size: 12; color: Theme.dim }
    Row {
        visible: Audio.source !== null
        spacing: 6
        Slide { width: root.width - 40; icon: Audio.source?.audio?.muted ? "mic_off" : "mic"; label: "Microphone"; value: Audio.source?.audio?.muted ? 0 : Audio.source?.audio?.volume ?? 0; onMoved: v => Audio.setOf(Audio.source, v) }
        IconButton { width: 34; height: 38; icon: Audio.source?.audio?.muted ? "mic_off" : "mic"; label: "Mute the microphone"; onAct: Audio.source.audio.muted = !Audio.source.audio.muted }
    }
    Txt { x: 4; visible: Audio.streams.length > 0; text: "Apps"; size: 12; color: Theme.dim }
    Repeater {
        model: Audio.streams.slice(0, 6)
        Column {
            id: stream
            required property var modelData
            width: root.width
            spacing: 4
            Txt { x: 4; width: parent.width - 8; text: stream.modelData.properties["application.name"] || Audio.name(stream.modelData); size: 12.5 }
            Slide { width: parent.width; height: 26; icon: Audio.glyph(value, stream.modelData.audio?.muted ?? false); label: stream.modelData.name; value: stream.modelData.audio?.volume ?? 0; onMoved: v => Audio.setOf(stream.modelData, v) }
        }
    }
}
