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

-- Super+M / Super+D alanları: uygulama nereden açılırsa açılsın oraya gider.
hl.window_rule({
    name      = "spotify-space",
    match     = { class = "^([Ss]potify)$" },
    workspace = "special:music",
})

hl.window_rule({
    name      = "discord-space",
    match     = { class = "^(discord)$" },
    workspace = "special:communication",
})

-- Fanusshell ayarlar penceresi: yüzen ve ortada.
hl.window_rule({
    name   = "fanusshell-settings",
    match  = { class = "^(org\\.quickshell)$", title = "^(Fanusshell Ayarlar)$" },
    float  = true,
    center = true,
})

-- Buzlu cam: yarı saydam kabuk katmanlarının arkasını bulanıklaştır.
-- xray: bulanıklık arkadaki pencerelerden değil duvar kağıdından alınır. Bu
-- olmadan zayıf ekran kartında menü animasyonları 30 kareye düşüyor.
for _, name in ipairs({ "launcher", "clipboard", "quick", "dock", "toast", "widgets", "osd", "overview", "keys" }) do
    hl.layer_rule({
        name         = "fanusshell-" .. name,
        match        = { namespace = "^fanusshell:" .. name .. "$" },
        blur         = true,
        ignore_alpha = 0.3, -- kartın dışındaki saydam alan bulanmasın
        xray         = true,
        no_anim      = true,
    })
end

-- Güç menüsü katmanı: arkasını bulanıklaştır. Açılış animasyonunu QML yaptığı
-- için Hyprland'in katman animasyonu kapalı.
hl.layer_rule({
    name         = "fanusshell-powermenu",
    match        = { namespace = "^fanusshell:powermenu$" },
    blur         = true,
    ignore_alpha = 0.2,
    xray         = true,
    no_anim      = true,
})
