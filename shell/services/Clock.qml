pragma Singleton

import Quickshell
import QtQuick
import qs.config

Singleton {
    readonly property date now: clock.date
    readonly property string time: at(now)
    readonly property string today: Qt.formatDate(now, "yyyy-MM-dd")
    readonly property string greeting: {
        const h = now.getHours();
        const hello = h < 5 || h > 22 ? "Good night" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening";
        const name = Config.general.name || Quickshell.env("USER");
        return name ? hello + ", " + name : hello;
    }

    function at(date) { return Qt.formatTime(date, Config.general.clock24 ? "HH:mm" : "h:mm AP"); }
    function minutes(m) { return at(new Date(2000, 0, 1, Math.floor(m / 60), m % 60)); }

    SystemClock { id: clock; precision: SystemClock.Minutes }
}
