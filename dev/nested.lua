-- Throwaway Hyprland config for dev/nested.sh.
hl.monitor({ output = "", mode = "1920x1080", position = "auto", scale = 1 })
hl.config({
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0 },
    animations = { enabled = true },
    general = { gaps_in = 6, gaps_out = 12, border_size = 1 },
    decoration = { rounding = 10 },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})
hl.layer_rule({ match = { namespace = "satin-.*" }, no_anim = true })
