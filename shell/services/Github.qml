pragma Singleton

import Quickshell
import QtQuick
import qs.config

// The public contributions page of one user.
Singleton {
    id: root

    property var days: ({})       // "2026-12-26" -> { level, count }
    readonly property string user: Config.feeds.github
    readonly property int today: days[Clock.today]?.count ?? 0
    readonly property int year: Object.values(days).reduce((s, d) => s + d.count, 0)
    onUserChanged: load()

    // The last n days, the oldest first.
    function last(n) {
        const t = Clock.now;
        return Array.from({ length: n }, (_, i) => {
            const d = new Date(t.getFullYear(), t.getMonth(), t.getDate() - (n - 1 - i));
            return Object.assign({ date: d }, days[Qt.formatDate(d, "yyyy-MM-dd")] ?? { level: 0, count: 0 });
        });
    }
    function load() {
        if (!Config.ready || !/^[A-Za-z0-9-]+$/.test(user)) { days = {}; return; }
        const r = new XMLHttpRequest();
        r.onreadystatechange = () => {
            if (r.readyState !== XMLHttpRequest.DONE || r.status !== 200) return;
            const counts = {}, out = {};
            r.responseText.replace(/<tool-tip[^>]*for="([^"]+)"[^>]*>\s*(No|[\d,]+) contribution/g, (_, id, n) => { counts[id] = n === "No" ? 0 : Number(n.replace(/,/g, "")); });
            r.responseText.replace(/<td[^>]*data-date="[^>]*>/g, tag => {
                const at = name => new RegExp(" " + name + '="([^"]*)"').exec(tag)?.[1] ?? "";
                out[at("data-date")] = { level: Number(at("data-level")), count: counts[at("id")] ?? 0 };
            });
            days = out;
        };
        r.open("GET", "https://github.com/users/" + user + "/contributions");
        r.send();
    }

    Timer { interval: 1800000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.load() }
}
