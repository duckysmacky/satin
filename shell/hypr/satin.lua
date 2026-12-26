-- What Satin needs from Hyprland. dofile() it from hyprland.lua, after your own settings.
-- Expects the shell at ~/.config/quickshell/satin.
local home = os.getenv("HOME")
local shell = home .. "/.config/quickshell/satin"
local exec = hl.dsp.exec_cmd

-- Blur, transparency and displays chosen in Satin's settings.
for _, name in ipairs({ "look.lua", "displays.lua" }) do
    local path = (os.getenv("SATIN_STATE") or home .. "/.local/state/satin") .. "/" .. name
    local f = io.open(path)
    if f then
        f:close()
        local ok, err = pcall(dofile, path)
        if not ok then print("satin/" .. name .. " failed: " .. tostring(err)) end
    end
end

-- Satin moves its own windows; a second animation on top would only smear them.
hl.layer_rule({ name = "satin", match = { namespace = "satin-.*" }, no_anim = true })

hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("qs -p " .. shell)
end)

local function key(keys, about, action, opts)
    opts = opts or {}
    opts.description = about
    hl.bind(keys, type(action) == "string" and hl.dsp.global("satin:" .. action) or action, opts)
end

-- Panels
key("SUPER + Space", "Start and search", "start")
key("SUPER + V", "Clipboard", "clips")
key("SUPER + N", "Home panel", "home")
key("SUPER + ALT + C", "To-do", "todo")
key("SUPER + ALT + D", "Calendar", "calendar")
key("SUPER + ALT + S", "Quick settings", "quick")
key("SUPER + I", "Settings", "settings")
key("SUPER + W", "Wallpapers", "wallpapers")
key("SUPER + GRAVE", "Power", "power")
key("CTRL + ALT + Delete", "Power", "power")

-- Windows
key("ALT + Tab", "Next window", "switch", { repeating = true })
key("SHIFT + ALT + Tab", "Previous window", "switchBack", { repeating = true })
key("ALT + Alt_L", nil, "switchDone", { release = true, transparent = true, non_consuming = true })

-- Actions
key("SUPER + ALT + L", "Lock", exec("pidof hyprlock || hyprlock -c " .. shell .. "/hypr/hyprlock.conf"))
key("SUPER + ALT + P", "Pick a colour", "colour")
key("SUPER + period", "Light or dark theme", "theme")
key("SUPER + SHIFT + W", "Hide the bar by itself", "bar")
key("SUPER + ALT + G", "Game mode", "game")
key("SUPER + ALT + O", "See-through windows", "windows")
key("CTRL + ALT + C", "Clear notifications", "clearNotes")
key("Print", "Screenshot of the screen", exec(shell .. "/scripts/screenshot.sh screen"))
key("SUPER + SHIFT + S", "Screenshot of an area", exec(shell .. "/scripts/screenshot.sh area"))
key("SUPER + R", "Record the screen, or stop", exec(shell .. "/scripts/record.sh"))

-- Media keys
local held, locked = { locked = true, repeating = true }, { locked = true }
hl.bind("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
hl.bind("XF86AudioMicMute", exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)
hl.bind("XF86AudioPlay", exec("playerctl play-pause"), locked)
hl.bind("XF86AudioNext", exec("playerctl next"), locked)
hl.bind("XF86AudioPrev", exec("playerctl previous"), locked)
hl.bind("XF86MonBrightnessUp", hl.dsp.global("satin:brightnessUp"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.global("satin:brightnessDown"), held)
