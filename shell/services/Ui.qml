pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

// Which panel is open, where, and which island it belongs to.
Singleton {
    id: root

    property string open: ""      // "", home, quick, start, clips, weather, calendar, cpu, memory, disk, ai, github, shot, settings, switcher
    property string page: ""      // a page inside of it
    property string screen: ""
    property var menu: null       // { screen, x, y, items: [{ name, icon, run, bad } | null] }, or `tray` instead of `items`

    // Bars and panel hosts have to agree on where things are.
    property var bars: ({})       // screen name -> Bar
    property string attached: ""  // "screen/island" whose glass is a panel right now
    property real panelWidth: 0

    readonly property var islands: ({ home: "pill", shot: "pill", quick: "status", weather: "status", calendar: "status", start: "apps", clips: "apps" })
    // Panels of their own in the middle of the screen.
    readonly property bool centred: open === "settings" || open === "switcher"
    readonly property string island: centred || !open ? "" : islands[open] ?? open
    readonly property string focusedScreen: Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? ""

    function show(what, on, at) {
        menu = null;
        page = at ?? "";
        screen = on || focusedScreen;
        open = what;
    }
    function toggle(what, on, at) {
        if (open === what && (!on || on === screen)) close();
        else show(what, on, at);
    }
    function close() {
        menu = null;
        open = "";
    }
    // Coordinates are those of the screen. A null item is a line between groups.
    function popup(items, on, x, y, above) { menu = { screen: on, x: x, y: y, items: items, above: above }; }
    // The menu of a tray icon.
    function popupTray(item, on, x, y) { menu = { screen: on, x: x, y: y, tray: item }; }
}
