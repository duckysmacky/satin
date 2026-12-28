pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick
import qs.config
import "../logic/alerts.js" as Alerts
import "../logic/words.js" as Words

Singleton {
    id: root

    readonly property var battery: UPower.displayDevice?.isLaptopBattery ? UPower.displayDevice : null
    readonly property real level: battery?.percentage ?? 0
    readonly property bool plugged: !UPower.onBattery
    readonly property int percent: Math.round(level * 100)
    readonly property bool low: battery !== null && percent <= 10 && !plugged
    readonly property string icon: plugged ? "battery_android_bolt" : percent > 95 ? "battery_android_full" : "battery_android_" + Math.min(6, Math.floor(level * 7))
    readonly property string left: {
        const s = plugged ? battery?.timeToFull : battery?.timeToEmpty;
        return s > 0 ? Words.span(s) : "";
    }

    readonly property int step: battery?.ready && !plugged ? Alerts.batteryStep(percent) : 101
    property int warned: 101    // only a charger arms the levels again, so a wavering charge does not repeat them

    onPluggedChanged: if (plugged) {
        warned = 101;
        Notes.dismiss({ id: 0 });
    }
    onStepChanged: {
        if (step >= warned) return;
        warned = step;
        if (Config.alerts.battery) Notes.warn(percent + "% battery left", step > 10 ? "Plug in soon" : step > 1 ? "Plug in now" : "About to shut down", icon, step <= 10);
    }

    readonly property var modes: [
        { key: PowerProfile.PowerSaver, name: "Efficiency", icon: "eco" },
        { key: PowerProfile.Balanced, name: "Balanced", icon: "speed" },
        { key: PowerProfile.Performance, name: "Performance", icon: "rocket_launch" },
    ].filter(m => m.key !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)
    readonly property var mode: modes.find(m => m.key === PowerProfiles.profile) ?? modes[1]

    readonly property string locker: "pidof hyprlock || hyprlock -c '" + Quickshell.shellDir + "/hypr/hyprlock.conf'"
    readonly property var actions: [
        { name: "Lock", icon: "lock", command: ["sh", "-c", locker] },
        { name: "Sleep", icon: "bedtime", command: ["sh", "-c", "(" + locker + ") & sleep 1; systemctl suspend"] },
        { name: "Log out", icon: "logout", command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { name: "Restart", icon: "restart_alt", command: ["systemctl", "reboot"] },
        { name: "Shut down", icon: "power_settings_new", command: ["systemctl", "poweroff"] },
    ]

    function use(m) { PowerProfiles.profile = m.key; }
    function run(name) { Quickshell.execDetached(actions.find(a => a.name === name).command); }
}
