pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import qs.config
import "../logic/alerts.js" as Alerts
import "../logic/words.js" as Words

Singleton {
    id: root

    property var items: []        // newest first: { id, app, title, body, icon, image, at, critical, ref }
    property var toast: null      // in the pill
    property var popups: []       // in a corner, newest first
    property var pinned: null     // returns to the pill after others, until dismissed
    property var code: null       // { code, from, copied }
    property bool held: false     // the pointer is on the toast
    property int own: -1
    property real lastSound: 0
    readonly property var sounds: Alerts.SOUNDS
    readonly property bool quiet: Config.alerts.quiet || Timers.focus || Game.on && Config.game.quiet

    function playSound(key) {
        const volume = Math.min(1, Math.max(0, Config.alerts.soundVolume));
        if (volume <= 0) return;
        const path = Alerts.soundPath(key ?? Config.alerts.soundName);
        Quickshell.execDetached(["pw-play", "--media-role", "Notification", "--volume", String(volume), path]);
    }

    function plain(s) { return s.replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&").trim(); }

    // Something Satin itself has to say; it is shown once and not kept.
    function tell(title, body, glyph) { show({ id: own--, app: "Satin", title: title, body: body, icon: "", image: "", glyph: glyph, at: Date.now(), critical: false, ref: null }); }

    // Takes the place of the warning before it, under an id no program gets.
    function warn(title, body, glyph, critical) {
        if (quiet && !critical) return;
        show({ id: 0, stays: Config.alerts.batteryStays, app: "Satin", title: title, body: body, icon: "", image: "", glyph: glyph, at: Date.now(), critical: critical, ref: null });
        if (Config.alerts.sound) playSound("dialog-warning");
    }

    function show(item) {
        if (Config.alerts.place === "pill") {
            if (item.stays) pinned = item;
            else if (pinned?.id === item.id) pinned = null;
            toast = item;
            if (!item.stays) timer.restart();
        } else if (Config.alerts.place !== "off") popups = [item, ...popups.filter(i => i.id !== item.id)].filter((i, n) => n < 4 || i.stays);
    }
    // It was on the screen for long enough.
    function over(item) {
        popups = popups.filter(i => i.id !== item.id);
        if (toast?.id === item.id) toast = pinned;
        if (item.ref && !items.includes(item)) item.ref.dismiss();
    }
    Connections { target: Config.alerts; function onPlaceChanged() { root.pinned = root.toast = null; root.popups = []; } }
    function open(item) {
        const actions = item.ref?.actions ?? [];
        const act = actions.find(a => a.identifier === "default");
        if (act) act.invoke();
        else if (item.ref) Apps.bring(item.ref.desktopEntry || item.app);
        dismiss(item);
    }
    function dismiss(item) {
        if (pinned?.id === item.id) pinned = null;
        if (toast?.id === item.id) toast = pinned;
        popups = popups.filter(i => i.id !== item.id);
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
                root.show(item);
                return;
            }
            // A program may replace what it said before.
            root.items = [item, ...root.items.filter(i => i.id !== item.id)];
            n.closed.connect(() => {
                root.items = root.items.filter(i => i.ref !== n);
                root.popups = root.popups.filter(i => i.ref !== n);
                if (root.toast?.ref === n) root.toast = root.pinned;
            });

            const code = Config.alerts.codes ? Words.loginCode(item.title + "\n" + item.body) : "";
            if (code) {
                root.code = { code: code, from: item.app, id: item.id, copied: false };
                forget.interval = 45000;
                forget.restart();
            }
            if (!n.lastGeneration && (!root.quiet || item.critical)) {
                root.show(item);
                const now = Date.now();
                if (Config.alerts.sound && !Alerts.silent(n.transient, n.hints, item.app, item.title) && now - root.lastSound >= 500) {
                    root.lastSound = now;
                    root.playSound();
                }
            }
        }
    }
    Timer {
        id: timer
        interval: Config.alerts.seconds * 1000
        running: root.toast !== null && !root.toast.stays && !root.held
        onTriggered: root.over(root.toast)
    }
    Timer { id: forget; onTriggered: root.code = null }
}
