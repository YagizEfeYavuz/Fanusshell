-- hyprlang'deki `exec-once`'ın Lua karşılığı: "hyprland.start" olayı yalnızca
-- oturum açılışında bir kez tetiklenir, config yeniden yüklenince tetiklenmez.
--
-- Burada bilerek HİÇBİR bar / panel başlatılmıyor.

local home = os.getenv("HOME")

-- Program kuruluysa başlat, değilse sessizce geç.
local function if_installed(bin, cmd)
    hl.exec_cmd("command -v " .. bin .. " >/dev/null && " .. (cmd or bin))
end

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")

    -- Yetki penceresi (polkit): bulunan ilk ajan.
    hl.exec_cmd([[for a in /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 /usr/libexec/polkit-gnome-authentication-agent-1 /usr/lib/polkit-kde-authentication-agent-1; do [ -x "$a" ] && exec "$a"; done]])
    if_installed("gnome-keyring-daemon", "gnome-keyring-daemon --start --components=secrets")

    -- Arayüz katmanı: -c fanusshell = ~/.config/quickshell/fanusshell, -n = ikinci kopya açma,
    -- -d = arka planda (daemon) çalış.
    hl.exec_cmd("qs -c fanusshell -n -d")

    hl.exec_cmd(home .. "/.local/bin/fanusshell wallpaper restore")
    hl.exec_cmd(home .. "/.local/bin/fanusshell night restore")
    if_installed("hypridle")
    if_installed("cliphist", "wl-paste --type text --watch cliphist store")
    if_installed("cliphist", "wl-paste --type image --watch cliphist store")
end)
