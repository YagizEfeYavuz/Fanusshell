-- Klavye düzeni keyboard.lua'da: install.sh bir kez yazar, sonra üzerine yazmaz.
local ok, kb = pcall(require, "keyboard")
kb = ok and type(kb) == "table" and kb or {}

hl.config({
    input = {
        kb_layout    = kb.layout or "tr",
        kb_variant   = kb.variant or "",
        repeat_delay = 250,
        repeat_rate  = 35,
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
            scroll_factor        = 0.3,
        },
    },
})

-- Üç parmak yatay: çalışma alanı değiştir.
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
