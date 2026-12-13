-- output = "" : adı özel olarak yazılmayan her ekran için geçerli kural.
-- Bağlı ekranları görmek için: hyprctl monitors
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- Örnek ikinci ekran:
-- hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1366x0", scale = 1 })
