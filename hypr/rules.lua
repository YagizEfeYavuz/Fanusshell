-- Pencere kuralları: match içindekiler koşul, dışındakiler uygulanan etki.
hl.window_rule({
    name           = "suppress-maximize",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name     = "xwayland-drag-fix",
    match    = { class = "^$", title = "^$", xwayland = true, float = true },
    no_focus = true,
})

hl.window_rule({
    name  = "float-dialogs",
    match = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol|nm-connection-editor)$" },
    float = true,
})

hl.window_rule({
    name  = "picture-in-picture",
    match = { title = "^([Pp]icture[- ]in[- ][Pp]icture)$" },
    float = true,
    pin   = true,
})

-- Güç menüsü katmanı: arkasını bulanıklaştır. Açılış animasyonunu QML yaptığı
-- için Hyprland'in katman animasyonu kapalı.
hl.layer_rule({
    name         = "fishy-powermenu",
    match        = { namespace = "^fishy:powermenu$" },
    blur         = true,
    ignore_alpha = 0.2,
    no_anim      = true,
})
