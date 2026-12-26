pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config
import "../logic/calc.js" as Calc
import "../logic/search.js" as Find
import "../logic/words.js" as Words

// Results are { title, sub, kind, icon | glyph, act, more: [{ name, glyph, act }] }.
Singleton {
    id: root

    property string query: ""
    property var files: []
    property var recent: []
    readonly property var results: query.trim() ? search(query.trim()) : []

    readonly property var commands: [
        { title: "Settings", glyph: "settings", words: "settings preferences options satin", act: () => Ui.show("settings") },
        { title: "Quick settings", glyph: "tune", words: "quick settings wifi bluetooth sound", act: () => Ui.show("quick") },
        { title: "Clipboard", glyph: "content_paste", words: "clipboard copied stash", act: () => Ui.show("clips") },
        { title: "Take a screenshot", glyph: "screenshot_region", words: "screenshot capture", act: () => root.shoot("area") },
        { title: "Pick a colour", glyph: "colorize", words: "color colour picker", act: () => root.pickColour() },
        { title: "Calendar", glyph: "calendar_month", words: "calendar month date events", act: () => Ui.show("calendar") },
        { title: "Displays", glyph: "monitor", words: "displays monitors screens resolution scale", act: () => Ui.show("settings", "", "Monitors") },
        { title: "Game mode", glyph: "sports_esports", words: "game mode performance", act: () => { Ui.close(); Game.toggle(); } },
        { title: "See-through windows", glyph: "opacity", words: "transparent transparency opacity windows", act: () => Config.look.seeThrough = !Config.look.seeThrough },
        { title: "Light or dark theme", glyph: "contrast", words: "theme dark light", act: () => Config.look.theme = Theme.dark ? "light" : "dark" },
        ...Power.actions.map(a => ({ title: a.name, glyph: a.icon, words: a.name, act: () => { Ui.close(); Power.run(a.name); } })),
    ]

    onQueryChanged: {
        files = [];
        if (Config.search.files && query.trim().length >= 3) wait.restart();
        else wait.stop();
    }

    function shoot(what) {
        Ui.close();
        // The panel has to be gone from the picture.
        Quickshell.execDetached(["sh", "-c", "sleep 0.35; exec \"$1\" \"$2\"", "_", Config.scripts + "/screenshot.sh", what]);
    }
    // `use` takes the colour; without it, it is copied.
    function pickColour(use) {
        Ui.close();
        picker.use = use ?? null;
        picker.running = true;
    }
    function fileActions(path) {
        return [
            { name: "Show in folder", glyph: "folder_open", act: () => { Ui.close(); Apps.url(path.replace(/\/[^/]*$/, "") || "/"); } },
            { name: "Copy path", glyph: "content_copy", act: () => { Ui.close(); Quickshell.clipboardText = path; } },
        ];
    }
    function appResult(e) {
        const pinned = Config.bar.pins.includes(e.id), start = Config.bar.startPins.includes(e.id);
        return {
            title: e.name, sub: e.genericName || e.comment, kind: "App", icon: Apps.icon(e.icon), id: e.id,
            act: () => { Ui.close(); Apps.launch(e); },
            more: [
                ...e.actions.slice(0, 3).map(a => ({ name: a.name, glyph: "arrow_outward", act: () => { Ui.close(); Apps.exec(a.command, "", false); } })),
                { name: pinned ? "Unpin from the bar" : "Pin to the bar", glyph: pinned ? "keep_off" : "keep", act: () => Apps.togglePin(e.id) },
                { name: start ? "Unpin from Start" : "Pin to Start", glyph: start ? "keep_off" : "keep", act: () => Apps.toggleStartPin(e.id) },
            ],
        };
    }

    function search(q) {
        const out = [];
        const go = address => () => { Ui.close(); Apps.url(address); };

        const sum = Calc.evaluate(q);
        if (sum !== null) {
            const shown = Calc.show(sum);
            out.push({ title: shown, sub: q, kind: "Copy", glyph: "calculate", act: () => { Ui.close(); Quickshell.clipboardText = shown; }, more: [] });
        }
        const timer = /^timer\s+(.+)$/i.exec(q), seconds = timer ? Words.duration(timer[1]) : 0;
        if (seconds) out.push({ title: "Timer for " + Words.countdown(seconds), sub: "", kind: "Start", glyph: "timer", act: () => { Ui.close(); Timers.start(seconds); }, more: [] });

        const short = Find.shortcut(q);
        if (short) out.push({ title: q.replace(/^\S+\s+/, ""), sub: short.name, kind: "Web", glyph: "travel_explore", act: go(short.url), more: [] });
        const address = Find.address(q);
        if (address) out.push({ title: address.replace(/^https?:\/\//, ""), sub: "Open the page", kind: "Web", glyph: "public", act: go(address), more: [] });

        const ranked = [
            ...Apps.all.map(e => [Math.max(Find.score(q, e.name), Find.score(q, e.genericName) - 250, ...e.keywords.map(k => Find.score(q, k) - 350)), () => appResult(e)]),
            ...commands.map(c => [Math.max(Find.score(q, c.title), Find.score(q, c.words) - 300) - 60, () => ({ title: c.title, sub: "", kind: "Satin", glyph: c.glyph, act: c.act, more: [] })]),
        ].filter(r => r[0] > 0).sort((a, b) => b[0] - a[0]).slice(0, 6);
        out.push(...ranked.map(r => r[1]()));

        for (const path of files.slice(0, Math.max(2, 6 - out.length)))
            out.push({ title: Stash.base(path), sub: path.replace(Config.home, "~").replace(/\/[^/]*$/, ""), kind: "File", glyph: "draft", path: path, act: go(path), more: fileActions(path) });

        const web = Find.web(Config.search.engine, q);
        return [...out.slice(0, 6), { title: q, sub: "Search with " + web.name, kind: "Web", glyph: "search", act: go(web.url), more: [] }];
    }

    Timer { id: wait; interval: 140; onTriggered: find.exec(["python3", Config.scripts + "/files.py", "find", ...root.query.trim().split(/\s+/)]) }
    Process {
        id: find
        stdout: StdioCollector { onStreamFinished: if (root.query.trim()) root.files = text.split("\n").filter(f => f) }
    }
    function loadRecent() { if (Config.search.recent) lately.running = true; }
    Process {
        id: lately
        command: ["python3", Config.scripts + "/files.py", "recent"]
        stdout: StdioCollector { onStreamFinished: root.recent = text.split("\n").filter(f => f).slice(0, 6) }
    }
    Process {
        id: picker
        property var use: null
        command: ["hyprpicker", ...(use ? [] : ["-a"]), "-f", "hex"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = /^#[0-9a-f]{6}/i.exec(text.trim())?.[0];
                if (picker.use) picker.use(found ?? "");
                else if (found) Notes.tell("Colour copied", found, "colorize");
            }
        }
    }
}
