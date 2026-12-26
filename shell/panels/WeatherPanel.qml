import QtQuick
import qs.components
import qs.config
import qs.services

FocusScope {
    id: root

    property var screen
    readonly property real low: Math.min(...Weather.days.map(d => d.low))
    readonly property real high: Math.max(...Weather.days.map(d => d.high))

    implicitWidth: 380
    implicitHeight: column.implicitHeight + 36

    component Emoji: Text { property real size: 18; font { family: "Noto Color Emoji"; pixelSize: size } horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }

    Column {
        id: column
        x: 18; y: 18
        width: root.width - 36
        spacing: 14
        Empty { width: parent.width; visible: !Weather.ready; icon: "cloud_off"; title: "No weather yet" }
        Item {
            visible: Weather.ready
            width: parent.width
            height: 70
            Emoji { x: 2; size: 46; height: parent.height; text: Weather.ready ? Weather.emoji(Weather.now.sky, Weather.now.day) : "" }
            Txt { x: 76; y: 0; text: Weather.ready ? Weather.degrees(Weather.now.temp) : ""; size: 36; strong: true }
            Txt { x: 77; y: 48; text: Weather.ready ? Weather.words(Weather.now.sky) + ", feels like " + Weather.degrees(Weather.now.feels) : ""; size: 12.5; color: Theme.dim }
            Txt { anchors.right: parent.right; y: 6; text: Config.weather.town; strong: true }
            Txt { anchors.right: parent.right; y: 26; text: Weather.ready ? Math.round(Weather.now.wind) + " km/h, " + Math.round(Weather.now.humidity) + "%" : ""; size: 11.5; color: Theme.dim }
        }
        Card {
            visible: Weather.ready
            width: parent.width
            height: 96
            Row {
                anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
                Repeater {
                    model: Weather.hours
                    Item {
                        id: hour
                        required property var modelData
                        required property int index
                        width: (column.width - 12) / Weather.hours.length
                        height: 96
                        Txt { width: parent.width; y: 9; horizontalAlignment: Text.AlignHCenter; text: hour.index ? hour.modelData.time.slice(0, 2) : "Now"; size: 11.5; color: Theme.dim }
                        Emoji { width: parent.width; y: 28; text: Weather.emoji(hour.modelData.sky, hour.modelData.day) }
                        Txt { width: parent.width; y: 53; horizontalAlignment: Text.AlignHCenter; text: Weather.degrees(hour.modelData.temp); strong: true }
                        Txt { width: parent.width; y: 73; horizontalAlignment: Text.AlignHCenter; text: hour.modelData.rain >= 10 ? hour.modelData.rain + "%" : ""; size: 11; color: Theme.accent }
                    }
                }
            }
        }
        Column {
            visible: Weather.ready
            width: parent.width
            Repeater {
                model: Weather.days
                Item {
                    id: day
                    required property var modelData
                    required property int index
                    width: column.width
                    height: 34
                    Txt { x: 4; height: parent.height; text: day.index ? Qt.formatDate(new Date(day.modelData.day + "T12:00"), "dddd") : "Today"; strong: day.index === 0 }
                    Emoji { x: 104; width: 28; height: parent.height; size: 17; text: Weather.emoji(day.modelData.sky, true) }
                    Txt { x: 140; width: 34; height: parent.height; horizontalAlignment: Text.AlignRight; text: Weather.degrees(day.modelData.low); color: Theme.dim }
                    Rectangle {
                        id: range
                        x: 184
                        width: parent.width - x - 44
                        height: 6
                        radius: 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.track
                        readonly property real degree: width / Math.max(1, root.high - root.low)
                        Rectangle { x: (day.modelData.low - root.low) * range.degree; width: Math.max(6, (day.modelData.high - day.modelData.low) * range.degree); height: 6; radius: 3; color: Theme.accent }
                    }
                    Txt { anchors.right: parent.right; height: parent.height; text: Weather.degrees(day.modelData.high); strong: true }
                }
            }
        }
    }
}
