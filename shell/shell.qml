//@ pragma UseQApplication
//@ pragma IconTheme Papirus
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import qs.bar
import qs.config
import qs.panels
import qs.services
// Its files are loaded by address, which only works for folders Quickshell has seen in an import.
import qs.settings as Pages

ShellRoot {
    id: root

    readonly property var screens: Config.bar.everyScreen ? Quickshell.screens : Quickshell.screens.slice(0, 1)

    Variants { model: root.screens; Bar {} }
    Variants { model: Quickshell.screens; Host {} }
    Popups {}

    component Key: GlobalShortcut { appid: "satin" }
    Key { name: "start"; description: "Start and search"; onPressed: Ui.toggle("start") }
    Key { name: "home"; description: "Home panel"; onPressed: Ui.toggle("home") }
    Key { name: "quick"; description: "Quick settings"; onPressed: Ui.toggle("quick") }
    Key { name: "clips"; description: "Clipboard"; onPressed: Ui.toggle("clips") }
    Key { name: "settings"; description: "Settings"; onPressed: Ui.toggle("settings") }
    Key { name: "switch"; description: "Next window"; onPressed: Switch.step(1) }
    Key { name: "todo"; description: "To-do"; onPressed: Ui.toggle("home", "", "todo") }
    Key { name: "power"; description: "Power"; onPressed: Ui.toggle("quick", "", "power") }
    Key { name: "wallpapers"; description: "Wallpapers"; onPressed: Ui.toggle("settings", "", "Wallpaper") }
    Key { name: "switchBack"; description: "Previous window"; onPressed: Switch.step(-1) }
    Key { name: "switchDone"; onPressed: Switch.done(); onReleased: Switch.done() }
    Key { name: "brightnessUp"; onPressed: Display.step(0.05) }
    Key { name: "brightnessDown"; onPressed: Display.step(-0.05) }
    Key { name: "theme"; onPressed: Config.look.theme = Theme.dark ? "light" : "dark" }
    Key { name: "bar"; onPressed: Config.bar.autoHide = !Config.bar.autoHide }
    Key { name: "game"; onPressed: Game.toggle() }
    Key { name: "windows"; onPressed: Config.look.seeThrough = !Config.look.seeThrough }
    Key { name: "calendar"; description: "Calendar"; onPressed: Ui.toggle("calendar") }
    Key { name: "clearNotes"; onPressed: Notes.clear() }
    Key { name: "colour"; onPressed: Search.pickColour() }

    IpcHandler {
        target: "satin"
        function toggle(panel: string): void { Ui.toggle(panel); }
        function open(panel: string, page: string): void { Ui.show(panel, "", page); }
        function close(): void { Ui.close(); }
        function shot(path: string): void { Stash.addShot(path); }
    }

    // Services that have something to do before anybody asks.
    readonly property var awake: [Blur.lua, Notes.items, Power.step, Stash.items, Theme.accent, Displays.list]
}
