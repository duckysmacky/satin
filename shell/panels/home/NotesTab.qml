import QtQuick
import qs.components
import qs.services
import "../../logic/words.js" as Words

Item {
    id: root

    Empty { anchors.centerIn: parent; visible: !Notes.items.length; icon: "notifications"; title: "Nothing new"; sub: Notes.quiet ? "Notifications are quiet" : "" }
    List {
        anchors { fill: parent; bottomMargin: Notes.items.length ? 34 : 0 }
        model: Notes.items
        delegate: Hot {
            id: row
            required property var modelData
            readonly property var actions: (modelData.ref?.actions ?? []).filter(a => a.identifier !== "default" && a.text)
            width: ListView.view.width - 6
            height: Math.max(54, text.height + 18)
            radius: 14
            label: modelData.app + ": " + modelData.title
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onAct: { Ui.close(); Notes.open(modelData); }
            onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) Notes.dismiss(modelData);
                else if (mouse.button === Qt.RightButton) Notes.mute(modelData.app);
            }
            Sender { x: 10; y: 10; note: row.modelData; size: 34 }
            Column {
                id: text
                x: 56; y: 9
                width: parent.width - 56 - 44
                Item {
                    width: parent.width
                    height: 18
                    Txt { width: Math.min(implicitWidth, parent.width - when.width - 8); text: row.modelData.title || row.modelData.app; strong: true }
                    Txt { id: when; anchors.right: parent.right; text: Words.ago(row.modelData.at, Clock.now.getTime()); size: 11.5; color: Theme.faint }
                }
                Txt { width: parent.width; text: row.modelData.body || row.modelData.app; size: 12.5; color: Theme.dim; wrapMode: Text.Wrap; maximumLineCount: 3 }
                Row {
                    visible: row.actions.length > 0
                    topPadding: 6
                    spacing: 6
                    Repeater {
                        model: row.actions.slice(0, 3)
                        Btn { required property var modelData; text: modelData.text; implicitHeight: 28; onAct: modelData.invoke() }
                    }
                }
            }
            IconButton { anchors { right: parent.right; rightMargin: 8 } y: 11; icon: "close"; size: 16; visible: row.containsMouse || containsMouse || activeFocus; label: "Dismiss"; onAct: Notes.dismiss(row.modelData) }
        }
    }
    Btn { anchors { right: parent.right; bottom: parent.bottom } visible: Notes.items.length > 0; kind: "quiet"; implicitHeight: 28; text: "Clear all"; onAct: Notes.clear() }
}
