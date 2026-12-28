# Satin

A glass desktop shell for Hyprland, built with [Quickshell](https://quickshell.org). Its look and ideas come from
[Smooth](https://github.com/fursonek/smooth), a shell for Windows 11 by fursonek.

![Home panel over the bar](docs/images/home.png)

| | |
|---|---|
| ![Settings](docs/images/settings.png) | ![Light theme and weather](docs/images/light.png) |

![Window switcher](docs/images/switcher.png)

## What it does

- **Bar** of separate glass islands on every monitor: apps with live previews, workspaces, status and clock, processor,
  memory, disk, AI limits and GitHub contributions. Drag them into any order, to the left, the centre or the right, put
  the bar at the top, or let it hide.
- **Pill** that shows what matters now: music, a timer, notifications, login codes, volume, screenshots.
- **Notifications** in the pill, at the top or in a corner, with warnings for a low battery.
- **Panels** that grow out of their island: home (player, timer, notifications, stash, to-do), Start and search,
  clipboard, quick settings, calendar, weather, system load.
- **Window switcher** with live pictures. Type to filter.
- **AI limits** of Claude, Codex, Antigravity and GitHub Copilot.
- **Displays**: arrangement, resolution, refresh rate, scale, rotation and mirroring. A change goes back by itself
  unless you keep it.
- **Game mode** without animations, blur, gaps and notifications, at full speed.
- **Settings window** for all of it, with a choice of nine Hyprland blurs, and glass that shows live windows, only the
  wallpaper, or nothing at all. All other windows can be see-through as well.
- Colours from the wallpaper, dark and light.

Search finds apps, files, settings and actions, and calculates. The calendar understands lines like
`Dentist tomorrow 3pm`.

## Install

Needs Hyprland with a Lua config and Quickshell. Tested with Hyprland 0.57 and Quickshell 0.3.2 (`quickshell-git`).

```sh
# Arch: official repositories and AUR
paru -S --needed quickshell-git awww python jq grim slurp wl-clipboard libnotify brightnessctl playerctl \
    wireplumber hyprlock hyprpicker hyprsunset papirus-icon-theme ttf-material-symbols-variable
# optional: music bars, screen recording
paru -S --needed cava gpu-screen-recorder

git clone https://github.com/duckysmacky/satin.git
ln -s "$PWD/satin/shell" ~/.config/quickshell/satin
```

Then load it at the end of `~/.config/hypr/hyprland.lua`. This adds the keys below, the blur and the autostart:

```lua
dofile(os.getenv("HOME") .. "/.config/quickshell/satin/hypr/satin.lua")
```

Only one notification service can run at a time, so stop others such as mako or dunst.

## Keys

| Keys | |
|---|---|
| `Super+Space` | Start and search |
| `Super+V` | Clipboard |
| `Super+N` | Home panel |
| `Super+Alt+C` | To-do |
| `Super+Alt+S` | Quick settings |
| `Super+Alt+D` | Calendar |
| `Super+I` | Settings |
| `Super+W` | Wallpapers |
| `Alt+Tab`, `Shift+Alt+Tab` | Switch windows |
| `Super+Shift+S`, `Print` | Screenshot of an area, of the screen |
| `Super+R` | Record the screen, or stop |
| `Super+Alt+P` | Pick a colour |
| `Super+.` | Light or dark |
| `Super+Shift+W` | Hide the bar by itself |
| `Super+Alt+G` | Game mode |
| `Super+Alt+O` | See-through windows |
| `Super+Alt+L` | Lock |
| `Ctrl+Alt+Delete` | Power |

Every panel can also be opened from a script:

```sh
qs -p ~/.config/quickshell/satin ipc call satin toggle home
```

## Files

- Settings: `~/.config/satin/config.json`. The settings window writes it, and edits by hand apply at once.
- Displays: `~/.local/state/satin/displays.lua`. Delete it to return to the monitors of your own configuration.
- To-dos, events and the clipboard: `~/.local/state/satin`. Things you copy stay on this computer; a password manager's
  copies are not kept if it marks them.

## What goes online

Weather comes from Open-Meteo and contributions from the public GitHub profile page. Both can be switched off under
Settings > Weather and feeds.

Codex leaves its limits on this computer. For Claude, Antigravity and GitHub Copilot, their own programs `claude`, `agy`
and `gh` are asked every ten minutes if they are installed. Settings > AI limits switches off each of them.

## Development

See [AGENTS.md](AGENTS.md).

## Licence

[GPL-3.0](LICENSE), like Smooth. The logos in `shell/icons` are from [Lobe Icons](https://github.com/lobehub/lobe-icons)
(MIT) and belong to their makers.
