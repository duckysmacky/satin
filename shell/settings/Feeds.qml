import QtQuick
import qs.components
import qs.config
import qs.services

Page {
    id: root

    property var found: []

    Option {
        title: "Town"
        sub: Config.weather.town || "None, no weather is loaded"
        Row {
            spacing: 6
            Field { id: town; width: 220; hint: "Search for a town"; icon: "location_on"; onAccepted: if (text.trim()) Weather.towns(text.trim(), v => root.found = v) }
            IconButton { visible: Config.weather.town !== ""; icon: "close"; label: "No weather"; onAct: Config.weather.town = "" }
        }
    }
    Repeater {
        model: root.found
        Hot {
            id: row
            required property var modelData
            width: root.width
            height: 40
            radius: 12
            label: modelData.name + ", " + modelData.about
            onAct: {
                const t = modelData;
                Object.assign(Config.weather, { latitude: t.latitude, longitude: t.longitude, town: t.name });
                town.text = "";
                root.found = [];
            }
            Txt { x: 16; width: parent.width - 32; height: parent.height; text: row.label }
        }
    }
    Check { title: "Fahrenheit"; of: Config.weather; key: "fahrenheit" }

    Section { text: "Feeds" }
    Line { title: "GitHub user"; sub: "Only the public page of contributions is read"; of: Config.feeds; key: "github"; hint: "None" }
    Check { title: "Keep what is copied"; sub: "Password managers that mark their text are left out"; of: Config.feeds; key: "clipboard" }
}
