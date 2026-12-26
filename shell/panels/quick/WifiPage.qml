import QtQuick
import qs.components
import qs.services

Column {
    id: root

    property var asks: null      // the network that wants a password
    property string wrong: ""

    spacing: 10
    Component.onCompleted: Network.scan(true)
    Component.onDestruction: Network.scan(false)

    function pick(n) {
        wrong = "";
        if (n.connected) n.disconnect();
        else if (n.known || !Network.secured(n)) n.connect();
        else asks = asks === n ? null : n;
    }

    Heading {
        width: parent.width
        back: true
        title: "Wi-Fi"
        sub: root.wrong
        onReturned: Ui.page = ""
        Hot { width: 42; height: 24; label: "Wi-Fi"; onAct: Network.toggleWifi(); Toggle { on: Network.enabled } }
    }
    List {
        width: parent.width
        height: 330
        model: Network.enabled ? Network.networks : []
        Empty { anchors.centerIn: parent; visible: !parent.count; icon: Network.enabled ? "wifi_find" : "wifi_off"; title: Network.enabled ? "Looking around" : "Wi-Fi is off" }
        delegate: Column {
            id: row
            required property var modelData
            readonly property bool open: root.asks === modelData
            width: ListView.view.width - 6
            Connections {
                target: row.modelData
                function onConnectionFailed(reason) {
                    root.wrong = "Could not connect to " + row.modelData.name;
                    if (Network.secured(row.modelData)) root.asks = row.modelData;
                }
            }
            Hot {
                width: parent.width
                height: 46
                radius: 13
                label: row.modelData.name
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onAct: root.pick(row.modelData)
                onClicked: mouse => {
                    if (mouse.button !== Qt.RightButton || !row.modelData.known) return;
                    const p = mapToItem(null, mouse.x, mouse.y);
                    Ui.popup([{ name: "Forget this network", icon: "delete", bad: true, run: () => row.modelData.forget() }], Ui.screen, p.x, p.y);
                }
                Rectangle { anchors.fill: parent; radius: 13; z: -1; visible: row.modelData.connected; color: Theme.card }
                Icon { x: 12; width: 22; height: parent.height; name: Network.bars(row.modelData.signalStrength); size: 20; color: row.modelData.connected ? Theme.accent : Theme.text }
                Column {
                    x: 46
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 90
                    Txt { width: parent.width; text: row.modelData.name; strong: row.modelData.connected }
                    Txt { visible: text; text: row.modelData.connected ? "Connected" : row.modelData.stateChanging ? "Connecting" : row.modelData.known ? "Saved" : ""; size: 11.5; color: Theme.dim }
                }
                Icon { anchors { right: parent.right; rightMargin: 14 } height: parent.height; visible: Network.secured(row.modelData); name: "lock"; size: 15; color: Theme.faint }
            }
            Row {
                visible: row.open
                x: 8
                spacing: 8
                bottomPadding: 8
                Field { id: password; width: row.width - 16 - join.width - 8; icon: "key"; hint: "Password"; secret: true; onAccepted: join.act(); onVisibleChanged: if (visible) input.forceActiveFocus() }
                Btn { id: join; height: 36; kind: "primary"; text: "Connect"; onAct: { if (!password.text) return; row.modelData.connectWithPsk(password.text); password.text = ""; root.asks = null; } }
            }
        }
    }
}
