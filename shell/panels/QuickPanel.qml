import Quickshell.Services.SystemTray
import QtQuick
import qs.components
import qs.config
import qs.services
import "quick"

FocusScope {
    id: root

    property var screen
    readonly property real pad: 16

    implicitWidth: 384
    implicitHeight: (page.item?.implicitHeight ?? 0) + 2 * pad

    Loader {
        id: page
        x: root.pad; y: root.pad
        width: root.width - 2 * root.pad
        height: root.height - 2 * root.pad
        focus: true
        sourceComponent: ({ wifi: wifi, bluetooth: bluetooth, sound: sound, power: power })[Ui.page] ?? front
        onLoaded: if (Motion.on) appear.restart()
        NumberAnimation { id: appear; target: page; property: "opacity"; from: 0; to: 1; duration: Motion.time(160) }
    }
    Component { id: wifi; WifiPage {} }
    Component { id: bluetooth; BluetoothPage {} }
    Component { id: sound; SoundPage {} }
    Component { id: power; PowerPage {} }

    // A tile that switches something, with a second half that leads to its page.
    component Wide: Hot {
        id: wide
        property string icon
        property string title
        property string sub
        property bool on: false
        property string opens
        width: (root.width - 2 * root.pad - 10) / 2
        height: 62
        radius: 17
        label: title + ", " + sub
        Rectangle { anchors.fill: parent; radius: 17; z: -1; color: wide.on ? Theme.accent : Theme.card; Behavior on color { ColorAnimation { duration: Motion.time(120) } } }
        Icon { x: 13; width: 22; height: parent.height; name: wide.icon; size: 21; filled: wide.on; color: wide.on ? Theme.onAccent : Theme.text }
        Column {
            x: 45
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 45 - 34
            Txt { width: parent.width; text: wide.title; strong: true; color: wide.on ? Theme.onAccent : Theme.text }
            Txt { width: parent.width; text: wide.sub; size: 11.5; color: wide.on ? Theme.fade(Theme.onAccent, 0.75) : Theme.dim }
        }
        IconButton { anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } width: 30; height: 46; radius: 12; icon: "chevron_right"; color: wide.on ? Theme.onAccent : Theme.dim; label: wide.title + " settings"; onAct: Ui.page = wide.opens }
    }
    component Small: Hot {
        id: small
        property string icon
        property string title
        property bool on: false
        width: (root.width - 2 * root.pad - 24) / 4
        height: 66
        radius: 15
        label: title
        Accessible.role: Accessible.Button
        Rectangle { anchors.fill: parent; radius: 15; z: -1; color: small.on ? Theme.accent : Theme.card; Behavior on color { ColorAnimation { duration: Motion.time(120) } } }
        Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 13; name: small.icon; size: 21; filled: small.on; color: small.on ? Theme.onAccent : Theme.text }
        Txt { x: 4; width: parent.width - 8; y: 41; horizontalAlignment: Text.AlignHCenter; text: small.title; size: 11.5; color: small.on ? Theme.onAccent : Theme.dim }
    }

    Component {
        id: front
        Column {
            spacing: 12
            Component.onCompleted: Display.look()

            Grid {
                columns: 2
                spacing: 10
                Wide { visible: Network.wifi !== null || Network.wired !== null; icon: Network.wired && !Network.wifi ? "lan" : Network.enabled ? "wifi" : "wifi_off"; title: Network.wired ? "Ethernet" : "Wi-Fi"; sub: Network.wired ? "Connected" : Network.enabled ? Network.name : "Off"; on: Network.enabled; opens: "wifi"; onAct: Network.toggleWifi() }
                Wide { visible: Network.adapter !== null; icon: Network.connected ? "bluetooth_connected" : "bluetooth"; title: "Bluetooth"; sub: !Network.adapter?.enabled ? "Off" : Network.connected?.name ?? "On"; on: Network.adapter?.enabled ?? false; opens: "bluetooth"; onAct: Network.toggleBluetooth() }
            }
            Row {
                spacing: 6
                Slide { width: root.width - 2 * root.pad - 40; icon: Audio.icon; label: "Volume"; value: Audio.muted ? 0 : Audio.volume; onMoved: v => Audio.set(v) }
                IconButton { anchors.verticalCenter: parent.verticalCenter; width: 34; height: 38; icon: "tune"; label: "Sound settings"; onAct: Ui.page = "sound" }
            }
            Slide { visible: Display.available; width: root.width - 2 * root.pad; icon: "light_mode"; label: "Brightness"; value: Display.level; onMoved: v => Display.set(v) }
            Grid {
                columns: 4
                spacing: 8
                Small { icon: "notifications_off"; title: "Quiet"; on: Config.alerts.quiet; onAct: Config.alerts.quiet = !Config.alerts.quiet }
                Small { icon: "target"; title: "Focus"; on: Timers.focus; onAct: Timers.focus ? Timers.stop() : Timers.start(Config.panel.focusMinutes * 60, true) }
                Small { icon: "nightlight"; title: "Night light"; on: Display.night; onAct: Display.night = !Display.night }
                Small { icon: "dark_mode"; title: "Dark"; on: Theme.dark; onAct: Config.look.theme = Theme.dark ? "light" : "dark" }
                Small { icon: "screenshot_region"; title: "Screenshot"; onAct: Search.shoot("area") }
                Small { icon: "colorize"; title: "Colour"; onAct: Search.pickColour() }
                Small { icon: Audio.muted ? "volume_off" : "volume_up"; title: "Mute"; on: Audio.muted; onAct: Audio.mute() }
                Small { icon: Power.mode?.icon ?? "speed"; title: Power.mode?.name ?? ""; on: false; onAct: Ui.page = "power" }
            }
            Flow {
                visible: SystemTray.items.values.length > 0
                width: root.width - 2 * root.pad
                spacing: 4
                Repeater {
                    model: SystemTray.items
                    TrayButton { required property var modelData; item: modelData }
                }
            }
            Item {
                width: root.width - 2 * root.pad
                height: 36
                Btn {
                    visible: Power.battery !== null
                    x: -4
                    height: 36
                    kind: "quiet"
                    icon: Power.icon
                    text: Power.percent + "%" + (Power.left ? "  " + Power.left + (Power.plugged ? " to full" : " left") : "")
                    onAct: Ui.page = "power"
                }
                Row {
                    anchors.right: parent.right
                    IconButton { width: 36; height: 36; icon: "lock"; label: "Lock"; onAct: { Ui.close(); Power.run("Lock"); } }
                    IconButton { width: 36; height: 36; icon: "settings"; label: "Settings"; onAct: Ui.show("settings", Ui.screen) }
                    IconButton {
                        width: 36; height: 36
                        icon: "power_settings_new"
                        label: "Power"
                        onAct: { const p = mapToItem(null, width / 2, 0); Ui.popup(Power.actions.map(a => ({ name: a.name, icon: a.icon, run: () => { Ui.close(); Power.run(a.name); } })), Ui.screen, p.x, p.y - 4); }
                    }
                }
            }
        }
    }
}
