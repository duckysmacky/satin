pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import qs.config
import "../logic/color.js" as Color

// What was copied. scripts/stash.py keeps the list, this shows it and passes wishes on.
Singleton {
    id: root

    property var items: []
    property var shot: null       // the screenshot waiting in the pill
    readonly property string script: Config.scripts + "/stash.py"
    readonly property var terminals: ["foot", "kitty", "alacritty", "org.wezfurlong.wezterm", "com.mitchellh.ghostty", "dev.warp.warp"]

    function run(...args) { Quickshell.execDetached({ command: ["python3", script, ...args], environment: { SATIN_STATE: Config.state } }); }
    function copy(item) { run("copy", item.id); }
    function pin(item) { run("pin", item.id); }
    function remove(item) { run("delete", item.id); if (shot?.id === item.id) shot = null; }
    function clear() { run("clear"); }
    function addFiles(urls) { run("files", ...urls.map(u => String(u))); }
    function keepCode(code, from) { run("code", code, from); }
    function addShot(path) {
        wanted = path;
        run("shot", path);
    }

    // Copies it and presses the keys for pasting in the window from before.
    function paste(item) {
        Ui.close();
        const shift = terminals.includes((Hyprland.activeToplevel?.wayland?.appId ?? "").toLowerCase());
        paster.exec({ command: ["sh", "-c", "python3 \"$1\" copy \"$2\" && sleep 0.15 && hyprctl dispatch \"$3\"", "_", script, item.id,
            `hl.dsp.send_shortcut({ mods = "CTRL${shift ? " SHIFT" : ""}", key = "V", window = "activewindow" })`], environment: { SATIN_STATE: Config.state } });
    }

    function link(item) { return item.kind === "text" && /^https?:\/\/\S+$/.test(item.text.trim()) ? item.text.trim() : ""; }
    function color(item) { return item.kind === "text" ? Color.parse(item.text) : null; }
    function base(path) { return path.replace(/\/+$/, "").split("/").pop(); }
    function title(item) {
        switch (item.kind) {
        case "image": return item.shot ? "Screenshot" : "Picture";
        case "files": return base(item.files[0]) + (item.files.length > 1 ? " +" + (item.files.length - 1) : "");
        case "code": return item.text.length < 5 ? item.text : item.text.slice(0, item.text.length / 2) + " " + item.text.slice(item.text.length / 2);
        }
        const url = link(item);
        return url ? url.replace(/^https?:\/\/(www\.)?/, "").replace(/\/$/, "") : item.text.trim().split("\n", 1)[0].slice(0, 200);
    }
    function about(item) {
        switch (item.kind) {
        case "image": return item.w ? item.w + " x " + item.h : "";
        case "files": return item.files[0].split("/").slice(-2, -1)[0] ?? "";
        case "code": return "Code from " + item.from;
        }
        const n = item.text.replace(/\s/g, "").length;
        return n > 60 && !link(item) ? n + " characters" : "";
    }
    function glyph(item) { return { image: "image", files: "draft", code: "key" }[item.kind] ?? (link(item) ? "link" : "match_case"); }

    property string wanted: ""
    onItemsChanged: {
        const found = wanted ? items.find(i => i.path === wanted) : null;
        if (!found) return;
        wanted = "";
        if (Config.alerts.shots) { shot = found; wait.restart(); }
    }
    Timer {
        id: wait
        interval: 9000
        onTriggered: if (Ui.open === "shot" || Pill.hovered) restart(); else root.shot = null
    }

    Process { id: paster }
    // A file that is not there yet cannot be watched, so it is made first.
    property bool made: false
    Process {
        running: true
        command: ["python3", root.script, "start"]
        environment: ({ SATIN_STATE: Config.state })
        onExited: root.made = true
    }
    FileView {
        path: root.made ? Config.state + "/stash.json" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: try { root.items = JSON.parse(text()).items ?? []; } catch (e) { root.items = []; }
    }
    Process {
        running: Config.ready && Config.feeds.clipboard
        command: ["wl-paste", "--watch", "python3", root.script, "add"]
        environment: ({ SATIN_STATE: Config.state })
    }
}
