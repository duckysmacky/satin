pragma Singleton

import Quickshell
import QtQuick
import "../logic/search.js" as Find

// The window switcher: the list, the choice, and what was typed to filter it.
Singleton {
    id: root

    property var all: []
    property string filter: ""
    property int at: 0
    readonly property var windows: filter ? all.filter(w => Find.score(filter, w.title + " " + (Apps.entryOf(w.appId)?.name ?? w.appId)) >= 0) : all
    onFilterChanged: at = 0

    function step(by) {
        if (Ui.open !== "switcher") {
            filter = "";
            all = Apps.byUse();
            at = 0;
            Ui.show("switcher");
        }
        if (windows.length) at = (at + by + windows.length) % windows.length;
    }
    function choose(i) {
        const w = windows[i ?? at];
        Ui.close();
        Apps.focus(w);
    }
    // Alt was let go. What was typed to filter needs Enter.
    function done() { if (Ui.open === "switcher" && !filter) choose(); }
    function shut(w) {
        w.close();
        all = all.filter(x => x !== w);
        at = Math.max(0, Math.min(at, windows.length - 1));
    }
}
