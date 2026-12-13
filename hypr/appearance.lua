-- Material You görünümü. Renkler colors.lua'dan gelir (matugen üretir).
local c = require("colors")
-- Ayarlar penceresinden seçilenler (yoksa aşağıdaki varsayılanlar).
local has_look, look = pcall(require, "look")
if not has_look then look = {} end

local function rgba(hex, alpha)
    return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

hl.config({
    general = {
        gaps_in          = look.gaps_in or 6,
        gaps_out         = look.gaps_out or 12, -- üst bar yok: dört kenarda eşit boşluk
        border_size      = look.border_size or 2,
        layout           = "dwindle",
        resize_on_border = true,
        col = {
            active_border   = rgba(c.primary),
            inactive_border = rgba(c.outline_variant, "99"),
        },
    },

    decoration = {
        rounding         = look.rounding or 18,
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
            enabled  = look.blur ~= false,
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
        -- Kilit ekranı çökerse hyprlock kilidi devralabilsin (bkz. scripts/lock.sh).
        allow_session_lock_restore = true,
        -- Duvar kağıdı programı yokken görünen zemin: en alttaki tonal yüzey.
        background_color         = rgba(c.surface),
    },
})
