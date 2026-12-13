local home = os.getenv("HOME")
local mod = "SUPER"

local apps = {
    terminal = "kitty",
    browser  = "firefox",
    files    = "nautilus",
    editor   = "code",
}

-- Quickshell IPC: çalışan "fanusshell" örneğindeki IpcHandler { target: "powermenu" }.
local powermenu = "qs ipc -c fanusshell call powermenu toggle"
-- Animasyonlu kilit; ikinci kopyayı açmaz, sorun olursa hyprlock'a geçer.
local lock = home .. "/.local/bin/fanusshell lock"

local function run(keys, cmd, opts)
    hl.bind(keys, hl.dsp.exec_cmd(cmd), opts)
end

-- Uygulamayı kendi gizli (special) çalışma alanında aç/kapat.
-- Kapalıysa alanı gösterip başlatır; başka yerde açıksa önce oraya taşır.
local function app_space(ws, cmd, class)
    local name = "special:" .. ws
    return function()
        local found = false
        for _, w in ipairs(hl.get_windows()) do
            if w.class and w.class:lower() == class then
                found = true
                if w.workspace.name ~= name then
                    hl.dispatch(hl.dsp.window.move({ window = w, workspace = name, follow = false }))
                end
            end
        end

        local shown = hl.get_active_special_workspace()
        local opening = not (shown and shown.name == name)
        hl.dispatch(hl.dsp.workspace.toggle_special(ws))
        if opening and not found then
            hl.dispatch(hl.dsp.exec_cmd(cmd))
        end
    end
end

hl.bind(mod .. " + M", app_space("music", "spotify", "spotify"))
hl.bind(mod .. " + D", app_space("communication", "discord", "discord"))

-- Uygulamalar
run(mod .. " + T", apps.terminal)
run(mod .. " + W", apps.browser)
run(mod .. " + E", apps.files)
run(mod .. " + C", apps.editor)

-- Super'e tek başına basıp bırakınca terminal.
run(mod .. " + SUPER_L", apps.terminal, { release = true })

-- Başlatıcı ve hızlı ayarlar
run(mod .. " + Space", "qs ipc -c fanusshell call launcher toggle")
run(mod .. " + A", "qs ipc -c fanusshell call corner toggle")
run(mod .. " + Tab", "qs ipc -c fanusshell call overview toggle")
run(mod .. " + F1", "qs ipc -c fanusshell call keys toggle")
run(mod .. " + V", "qs ipc -c fanusshell call clipboard toggle")

-- Güç menüsü ve oturum
run("CTRL + ALT + Delete", powermenu)
run(mod .. " + Escape", powermenu)
run(mod .. " + I", "qs ipc -c fanusshell call settings toggle")
run(mod .. " + L", lock)
run(mod .. " + SHIFT + L", home .. "/.local/bin/fanusshell suspend")

-- Duvar kağıdı: rastgele seç, renkleri yeniden üret.
run(mod .. " + SHIFT + W", home .. "/.local/bin/fanusshell wallpaper random")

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
local fanusshell = home .. "/.local/bin/fanusshell"
run(mod .. " + SHIFT + S", fanusshell .. " shot region")
run("Print", fanusshell .. " shot screen")
-- Ekran kaydı: aynı tuşlar durdurur.
run(mod .. " + SHIFT + R", fanusshell .. " record region")
run(mod .. " + ALT + R", fanusshell .. " record screen")

-- Medya tuşları (locked: kilit ekranında da çalışır)
local held = { locked = true, repeating = true }
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", held)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", held)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
run("XF86MonBrightnessUp", "brightnessctl -e4 -n2 set 5%+ && qs ipc -c fanusshell call osd brightness", held)
run("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%- && qs ipc -c fanusshell call osd brightness", held)
run("XF86AudioPlay", "playerctl play-pause", { locked = true })
run("XF86AudioPause", "playerctl play-pause", { locked = true })
run("XF86AudioNext", "playerctl next", { locked = true })
run("XF86AudioPrev", "playerctl previous", { locked = true })
