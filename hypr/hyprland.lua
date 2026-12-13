-- ============================================================================
-- Fanusshell — Hyprland ana giriş noktası (Hyprland >= 0.55, yerel Lua config)
-- ============================================================================
-- Hyprland bu dosyayı gömülü Lua yorumlayıcısıyla doğrudan çalıştırır; ayrı bir
-- üretici ya da köprü yoktur. `require("x")` aynı klasördeki x.lua'yı yükler.
--
-- Sıra önemli: bir modül hata verirse ondan SONRAKİLER yüklenmez. Bu yüzden
-- kısayollar erkenden geliyor; görünümde hata olsa bile terminal açılabilir.

require("env")        -- ortam değişkenleri
require("monitors")   -- ekranlar
require("input")      -- klavye, fare, touchpad
require("keybinds")   -- kısayollar
require("appearance") -- boşluk, köşe, gölge, blur, renk (colors.lua'yı kullanır)
require("animations") -- yay ve bezier eğrileri
require("rules")      -- pencere ve katman kuralları
require("autostart")  -- oturum açılışında başlayanlar

-- Kişisel eklemeler: repo'da yok, install.sh üzerine yazmaz.
local user = os.getenv("HOME") .. "/.config/hypr/user.lua"
local f = io.open(user, "r")
if f then
    f:close()
    require("user")
end
