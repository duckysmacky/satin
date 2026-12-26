import QtQuick
import qs.components
import qs.config
import qs.services

Item {
    id: root

    property var bar
    property string key

    implicitWidth: row.implicitWidth + 12

    component Part: Hot {
        default property alias content: inner.data
        property string opens
        anchors.verticalCenter: parent.verticalCenter
        width: inner.implicitWidth + 18
        height: 32
        radius: 16
        onAct: Ui.toggle(opens, root.bar.screen.name)
        Row { id: inner; x: 9; height: parent.height; spacing: 6 }
    }
    Row {
        id: row
        x: 6
        height: parent.height

        Part {
            visible: Weather.ready
            opens: "weather"
            label: Weather.ready ? "Weather, " + Weather.degrees(Weather.now.temp) : ""
            Text { text: Weather.ready ? Weather.emoji(Weather.now.sky, Weather.now.day) : ""; font { pixelSize: 15; family: "Noto Color Emoji" } height: parent.height; verticalAlignment: Text.AlignVCenter; layer.enabled: Config.look.tintIcons; layer.effect: Accented {} }
            Txt { text: Weather.ready ? Weather.degrees(Weather.now.temp) : ""; strong: true; height: parent.height }
        }
        Part {
            opens: "quick"
            label: "Quick settings, " + Network.name + ", " + Math.round(Audio.volume * 100) + "%"
            onWheel: wheel => Audio.set(Audio.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
            Icon { visible: Notes.quiet; name: Timers.focus ? "target" : "notifications_off"; size: 16; color: Theme.accent; height: parent.height }
            Icon { visible: Display.night; name: "nightlight"; size: 16; color: Theme.warn; height: parent.height }
            Icon { name: Network.icon; size: 18; color: Network.online ? Theme.bar(Theme.text) : Theme.dim; height: parent.height }
            Icon { name: Audio.icon; size: 18; color: Audio.muted ? Theme.dim : Theme.bar(Theme.text); height: parent.height }
            Icon { visible: Power.battery !== null; name: Power.icon; size: 19; color: Power.low ? Theme.bad : Theme.bar(Theme.text); height: parent.height }
            Txt { visible: Power.battery !== null; text: Power.percent + "%"; size: 12.5; color: Power.low ? Theme.bad : Theme.dim; height: parent.height }
        }
        Part {
            opens: "calendar"
            label: Qt.formatDate(Clock.now, "dddd, d MMMM") + ", " + Clock.time
            Txt { text: Qt.formatDate(Clock.now, "ddd d"); color: Theme.dim; height: parent.height }
            Txt { text: Clock.time; strong: true; size: 13.5; height: parent.height }
        }
    }
}
