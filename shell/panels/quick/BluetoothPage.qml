import QtQuick
import qs.components
import qs.services

Column {
    id: root

    readonly property bool on: Network.adapter?.enabled ?? false

    spacing: 10
    Component.onDestruction: if (Network.adapter?.discovering) Network.adapter.discovering = false

    Heading {
        width: parent.width
        back: true
        title: "Bluetooth"
        onReturned: Ui.page = ""
        IconButton { visible: root.on; icon: Network.adapter?.discovering ? "stop" : "search"; label: "Look for new devices"; color: Network.adapter?.discovering ? Theme.accent : Theme.dim; onAct: Network.adapter.discovering = !Network.adapter.discovering }
        Hot { anchors.verticalCenter: parent.verticalCenter; width: 42; height: 24; label: "Bluetooth"; onAct: Network.toggleBluetooth(); Toggle { on: root.on } }
    }
    List {
        width: parent.width
        height: 330
        model: root.on ? Network.devices : []
        Empty { anchors.centerIn: parent; visible: !parent.count; icon: root.on ? "bluetooth_searching" : "bluetooth_disabled"; title: root.on ? "No devices yet" : "Bluetooth is off"; sub: root.on ? "Search for one with the button above" : "" }
        delegate: Hot {
            id: row
            required property var modelData
            width: ListView.view.width - 6
            height: 46
            radius: 13
            label: modelData.name
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onAct: modelData.connected ? modelData.disconnect() : modelData.paired ? modelData.connect() : modelData.pair()
            onClicked: mouse => {
                if (mouse.button !== Qt.RightButton || !modelData.paired) return;
                const p = mapToItem(null, mouse.x, mouse.y), device = modelData;
                Ui.popup([{ name: "Forget this device", icon: "delete", bad: true, run: () => device.forget() }], Ui.screen, p.x, p.y);
            }
            Rectangle { anchors.fill: parent; radius: 13; z: -1; visible: row.modelData.connected; color: Theme.card }
            Icon { x: 12; width: 22; height: parent.height; name: /head|audio/.test(row.modelData.icon) ? "headphones" : /mouse/.test(row.modelData.icon) ? "mouse" : /keyboard/.test(row.modelData.icon) ? "keyboard" : /phone/.test(row.modelData.icon) ? "smartphone" : "bluetooth"; size: 20; color: row.modelData.connected ? Theme.accent : Theme.text }
            Column {
                x: 46
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 100
                Txt { width: parent.width; text: row.modelData.name; strong: row.modelData.connected }
                Txt { text: row.modelData.pairing ? "Pairing" : row.modelData.connected ? "Connected" : row.modelData.paired ? "Paired" : "New"; size: 11.5; color: Theme.dim }
            }
            Txt { anchors { right: parent.right; rightMargin: 14 } height: parent.height; visible: row.modelData.connected && row.modelData.batteryAvailable; text: Math.round(row.modelData.battery * 100) + "%"; size: 12.5; color: Theme.dim }
        }
    }
}
