pragma Singleton

import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import QtQuick

Singleton {
    id: root

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var current: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property bool enabled: Networking.wifiEnabled
    readonly property bool online: wired !== null || current !== null
    readonly property string name: wired ? "Ethernet" : current?.name ?? "Not connected"
    readonly property string icon: wired ? "lan" : !enabled ? "wifi_off" : current ? bars(current.signalStrength) : "signal_wifi_bad"
    readonly property var networks: (wifi?.networks.values ?? []).filter(n => n.name)
        .sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength)

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: (adapter?.devices.values ?? []).filter(d => d.paired || d.connected || adapter.discovering && d.name)
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    readonly property var connected: devices.find(d => d.connected) ?? null

    function bars(strength) { return strength > 0.75 ? "wifi" : strength > 0.4 ? "wifi_2_bar" : "wifi_1_bar"; }
    function toggleWifi() { Networking.wifiEnabled = !Networking.wifiEnabled; }
    function toggleBluetooth() { if (adapter) adapter.enabled = !adapter.enabled; }
    function scan(on) { if (wifi) wifi.scannerEnabled = on; }
    function secured(n) { return n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe; }
}
