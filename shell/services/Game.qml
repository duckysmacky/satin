pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import qs.config

// Everything out of the way of a game: no effects from Hyprland, quiet, and the computer at full speed.
Singleton {
    id: root

    readonly property alias on: kept.on
    readonly property string lua: "hl.config({ animations = { enabled = false }, decoration = { rounding = 0, active_opacity = 1, inactive_opacity = 1, "
        + "blur = { enabled = false }, shadow = { enabled = false } }, general = { gaps_in = 0, gaps_out = 0, border_size = 0 } })"

    function toggle() {
        kept.on = !kept.on;
        if (kept.on) {
            strip();
            if (Config.game.performance && Power.plugged && PowerProfiles.hasPerformanceProfile && PowerProfiles.profile !== PowerProfile.Performance) {
                kept.before = PowerProfiles.profile;
                PowerProfiles.profile = PowerProfile.Performance;
            }
        } else {
            // The configuration knows best what it was like.
            tell.exec(["hyprctl", "reload"]);
            if (kept.before >= 0 && PowerProfiles.profile === PowerProfile.Performance) PowerProfiles.profile = kept.before;
            kept.before = -1;
        }
    }
    function strip() { tell.exec(["hyprctl", "eval", lua]); }

    PersistentProperties {
        id: kept
        reloadableId: "game"
        property bool on: false
        property int before: -1    // the power profile to return to
    }
    Process { id: tell }
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded" && root.on) root.strip(); }
    }
}
