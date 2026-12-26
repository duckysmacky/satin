# Satin

Quickshell shell for Hyprland. QML in `shell/`, a few Python and shell scripts, no build step except the shaders.

## Layout

- `shell/shell.qml`: windows, global shortcuts, IPC
- `shell/config/Config.qml`: every setting and its default
- `shell/services/`: singletons with state and system access; `Ui` knows which panel is open
- `shell/bar/`, `shell/panels/`, `shell/settings/`: what is on the screen
- `shell/components/`: shared controls. Use `Hot`, `Card`, `Txt`, `Icon` and `Field` instead of raw items
- `shell/logic/`: plain JavaScript without Quickshell, tested in `tests/tst_logic.qml`
- `shell/scripts/`: helpers, tested in `tests/test_scripts.py`
- `shell/hypr/`: the Hyprland side (keys, blur, autostart, lock screen)
- `shell/icons/`: logos of AI makers, white, coloured by `Logo`
- `shell/shaders/`: run `build.sh` after changing a `.frag`

## Checks

```sh
tests/run.sh
python3 tests/test_scripts.py
dev/nested.sh start 1920x1080 2560x1440
SATIN_CONFIG=/tmp/satin/config SATIN_STATE=/tmp/satin/state dev/nested.sh run qs -p "$PWD/shell"
dev/nested.sh run grim -o T1 /tmp/shot.png
dev/nested.sh stop
```

Try changes in the nested session, not in the one the user works in. It has its own session bus but shares the system
bus: Wi-Fi, Bluetooth, brightness and power profile are the real ones there.

## Pitfalls

- Quickshell only finds folders that are reached through an import from `shell.qml`.
- `Screen` is taken by QtQuick, so the service is called `Display`.
- Hyprland takes an empty blur region for the whole window. Set `blurRegion` to null instead.
- A panel holds the keyboard while it is open. Focus windows with `Apps.focus()`, which waits until it lets go.
- If `~/.config/quickshell/shell.qml` exists, `qs -c <name>` does not work. Use `qs -p <path>`.
- QML's JavaScript has no `String.matchAll` and no `Object.fromEntries`.
- A `FileView` never notices a file that did not exist when it started.
- `hl.monitor` keeps what is left out: mirroring only ends with `mirror = ""`.

## Style

- ASCII only in code and docs
- Comments only for what the code cannot show
- A known shortcut is marked `shortcut: <limit>, <when to upgrade>`
