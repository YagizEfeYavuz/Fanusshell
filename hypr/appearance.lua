-- Material You görünümü. Renkler colors.lua'dan gelir (matugen üretir).
local c = require("colors")

local function rgba(hex, alpha)
    return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

hl.config({
    general = {
        gaps_in          = 6,
        gaps_out         = 12, -- üst bar yok: dört kenarda eşit boşluk
        border_size      = 2,
        layout           = "dwindle",
        resize_on_border = true,
        col = {
            active_border   = rgba(c.primary),
            inactive_border = rgba(c.outline_variant, "99"),
        },
    },

    decoration = {
        rounding         = 18,
        rounding_power   = 2.4, -- 2 = daire yayı; büyüdükçe "squircle"
        active_opacity   = 1.0,
        inactive_opacity = 0.96,
        shadow = {
            enabled      = true,
            range        = 18,
            render_power = 3,
            color        = rgba(c.shadow, "55"),
        },
        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.17,
            popups   = true,
        },
    },

    dwindle = { preserve_split = true },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        -- Duvar kağıdı programı yokken görünen zemin: en alttaki tonal yüzey.
        background_color         = rgba(c.surface),
    },
})
