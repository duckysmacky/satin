pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import qs.config
import "../logic/words.js" as Words

Singleton {
    id: root

    property var items: []        // newest first: { id, app, title, body, icon, image, at, critical, ref }
    property var toast: null
    property var code: null       // { code, from, copied }
    property bool held: false     // the pointer is on the toast
    property int own: -1
    readonly property bool quiet: Config.alerts.quiet || Timers.focus || Game.on && Config.game.quiet

    function plain(s) { return s.replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&").trim(); }

    // Something Satin itself has to say; it is shown once and not kept.
    function tell(title, body, glyph) { show({ id: own--, app: "Satin", title: title, body: body, icon: "", image: "", glyph: glyph, at: Date.now(), critical: false, ref: null }); }

    function show(item) {
        toast = item;
        timer.restart();
    }
    function open(item) {
        const actions = item.ref?.actions ?? [];
        const act = actions.find(a => a.identifier === "default");
        if (act) act.invoke();
        else if (item.ref) Apps.bring(item.ref.desktopEntry || item.app);
        dismiss(item);
    }
    function dismiss(item) {
        if (toast?.id === item.id) toast = null;
        items = items.filter(i => i.id !== item.id);
        item.ref?.dismiss();
    }
    function clear() { for (const i of items.slice()) dismiss(i); }
    function mute(app) { Config.alerts.muted = Config.toggled(Config.alerts.muted, app); }
    function copyCode() {
        Stash.keepCode(code.code, code.from);
        Quickshell.clipboardText = code.code;
        code = Object.assign({}, code, { copied: true });
        forget.interval = 1500;
        forget.restart();
    }

    NotificationServer {
        keepOnReload: true
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        persistenceSupported: true

        onNotification: n => {
            const item = {
                id: n.id, app: n.appName || "Unknown", title: root.plain(n.summary), body: root.plain(n.body), icon: n.appIcon || n.desktopEntry || "",
                image: n.image.startsWith("image://icon") ? "" : n.image, glyph: "", at: Date.now(), critical: n.urgency === NotificationUrgency.Critical, ref: n,
            };
            if (Config.alerts.muted.includes(item.app)) return;

            n.tracked = true;
            // What only comments on the moment, like a new keyboard layout, is not worth keeping.
            if (n.transient || n.hints["x-canonical-private-synchronous"]) {
                if (Config.alerts.inPill) root.show(item);
                return;
            }
            // A program may replace what it said before.
            root.items = [item, ...root.items.filter(i => i.id !== item.id)];
            n.closed.connect(() => {
                root.items = root.items.filter(i => i.ref !== n);
                if (root.toast?.ref === n) root.toast = null;
            });

            const code = Config.alerts.codes ? Words.loginCode(item.title + "\n" + item.body) : "";
            if (code) {
                root.code = { code: code, from: item.app, copied: false };
                forget.interval = 45000;
                forget.restart();
            }
            if (Config.alerts.inPill && !n.lastGeneration && (!root.quiet || item.critical)) root.show(item);
        }
    }
    Timer {
        id: timer
        interval: Config.alerts.seconds * 1000
        running: root.toast !== null && !root.held
        onTriggered: {
            const t = root.toast;
            root.toast = null;
            if (t?.ref && !root.items.includes(t)) t.ref.dismiss();
        }
    }
    Timer { id: forget; onTriggered: root.code = null }
}
