local home = os.getenv("HOME")
local mod = "SUPER"

local apps = {
    terminal = "foot",
    browser  = "firefox",
    files    = "nautilus",
    editor   = "code",
}

-- Quickshell IPC: çalışan "fishy" örneğindeki IpcHandler { target: "powermenu" }.
local powermenu = "qs ipc -c fishy call powermenu toggle"
-- hypridle çalışıyorsa kilidi o yönetir; çalışmıyorsa hyprlock doğrudan açılır.
local lock = "pidof hypridle >/dev/null && loginctl lock-session || pidof hyprlock || hyprlock"

local function run(keys, cmd, opts)
    hl.bind(keys, hl.dsp.exec_cmd(cmd), opts)
end

-- Uygulamalar
run(mod .. " + T", apps.terminal)
run(mod .. " + W", apps.browser)
run(mod .. " + E", apps.files)
run(mod .. " + C", apps.editor)

-- Güç menüsü ve oturum
run("CTRL + ALT + Delete", powermenu)
run(mod .. " + Escape", powermenu)
run(mod .. " + L", lock)
run(mod .. " + SHIFT + L", "systemctl suspend")

-- Duvar kağıdı: rastgele seç, renkleri yeniden üret.
run(mod .. " + SHIFT + W", home .. "/.local/bin/fishy wallpaper random")

-- Pencereler
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + ALT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pin())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

hl.bind("ALT + Tab", hl.dsp.window.cycle_next())

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Çalışma alanları: SUPER+n git, SUPER+ALT+n taşı, SUPER+SHIFT+n sessizce taşı
for i = 1, 10 do
    local key = i % 10 -- 10. alan 0 tuşunda
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + ALT + " .. key, hl.dsp.window.move({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + ALT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Ekran görüntüsü
run(mod .. " + SHIFT + S", [[grim -g "$(slurp)" - | wl-copy]])
run("Print", [[mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png]])

-- Medya tuşları (locked: kilit ekranında da çalışır)
local held = { locked = true, repeating = true }
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", held)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", held)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
run("XF86MonBrightnessUp", "brightnessctl -e4 -n2 set 5%+", held)
run("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-", held)
run("XF86AudioPlay", "playerctl play-pause", { locked = true })
run("XF86AudioPause", "playerctl play-pause", { locked = true })
run("XF86AudioNext", "playerctl next", { locked = true })
run("XF86AudioPrev", "playerctl previous", { locked = true })
