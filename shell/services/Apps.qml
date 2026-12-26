pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs.config

Singleton {
    id: root

    readonly property var all: DesktopEntries.applications.values.filter(e => !e.noDisplay).sort((a, b) => a.name.localeCompare(b.name))
    readonly property var windows: ToplevelManager.toplevels.values
    readonly property var pins: Config.bar.pins
    property var starting: ({})   // id -> true until its window is there
    signal started(string id)

    // Apps on the bar: the pinned ones, then whatever else is open. [{ id, entry, name, icon, windows }]
    readonly property var tasks: {
        const out = pins.map(id => task(id));
        for (const w of windows) {
            const id = idOf(w.appId);
            let t = out.find(x => x.id === id);
            if (!t) out.push(t = task(id));
            t.windows.push(w);
        }
        return out;
    }
    onTasksChanged: {
        const still = Object.keys(starting).filter(id => !tasks.find(t => t.id === id)?.windows.length);
        if (still.length !== Object.keys(starting).length) starting = still.reduce((all, id) => Object.assign(all, { [id]: true }), {});
    }

    function on(screen) {
        if (!Config.bar.ownApps) return tasks;
        return tasks.map(t => Object.assign({}, t, { windows: t.windows.filter(w => w.screens.some(s => s?.name === screen)) })).filter(t => t.windows.length || pins.includes(t.id));
    }
    // Some programs give a folder along with the name of the icon.
    function trayIcon(item) {
        const at = item.icon.indexOf("?path=");
        return at < 0 ? item.icon : "file://" + item.icon.slice(at + 6) + "/" + item.icon.slice(0, at).replace(/^image:\/\/icon\//, "");
    }
    function entryOf(appId) { return appId ? DesktopEntries.byId(appId) ?? DesktopEntries.heuristicLookup(appId) : null; }
    function idOf(appId) { return entryOf(appId)?.id ?? appId; }
    function task(id) {
        const e = entryOf(id);
        return { id: id, entry: e, name: e?.name ?? id ?? "?", icon: icon(e?.icon || id), windows: [] };
    }
    // "" when the theme has nothing; then the first letter of the name has to do.
    function icon(name) {
        if (!name) return "";
        return name.startsWith("/") ? "file://" + name : name.includes("://") ? name : Quickshell.iconPath(name, true) || Quickshell.iconPath(name.toLowerCase(), true);
    }
    function urgent(w) { return Hyprland.toplevels.values.find(h => h.wayland === w)?.urgent ?? false; }

    function launch(entry) {
        if (!entry) return;
        starting = Object.assign({}, starting, { [entry.id]: true });
        started(entry.id);
        giveUp.restart();
        exec(entry.command, entry.workingDirectory, entry.runInTerminal);
    }
    function exec(command, dir, terminal) {
        Quickshell.execDetached({ command: terminal ? ["sh", "-c", "for t in foot kitty alacritty; do command -v $t >/dev/null && exec $t -e \"$@\"; done", "_", ...command] : command, workingDirectory: dir || Config.home });
    }
    function url(address) { Quickshell.execDetached(["xdg-open", address]); }

    // An open panel has the keyboard, and when it lets go Hyprland returns to the window from before. Only then ask.
    property var next: null
    function focus(w) {
        next = w ?? null;
        handover.restart();
    }
    Timer { id: handover; interval: 50; onTriggered: { root.next?.activate(); root.next = null; } }

    // A click on an app: open it, bring it forward, or go on to its next window.
    function click(t) {
        if (!t.windows.length) return launch(t.entry);
        const at = t.windows.findIndex(w => w.activated);
        focus(t.windows[(at + 1) % t.windows.length]);
    }
    function bring(name) {
        const id = idOf(name).toLowerCase();
        focus(windows.find(w => idOf(w.appId).toLowerCase() === id || w.appId.toLowerCase() === name.toLowerCase()));
    }
    function togglePin(id) { Config.bar.pins = Config.toggled(pins, id); }
    function toggleStartPin(id) { Config.bar.startPins = Config.toggled(Config.bar.startPins, id); }

    // Windows by when they were last used, the current one first.
    property var used: []
    function byUse() {
        const order = w => used.includes(w) ? used.indexOf(w) : used.length;
        return windows.slice().sort((a, b) => order(a) - order(b));
    }
    Connections {
        target: ToplevelManager
        function onActiveToplevelChanged() {
            const w = ToplevelManager.activeToplevel;
            if (w) root.used = [w, ...root.used.filter(x => x !== w && root.windows.includes(x))];
        }
    }

    Timer { id: giveUp; interval: 8000; onTriggered: root.starting = {} }
}
