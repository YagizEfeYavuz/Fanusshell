# Kurulum klavye düzenini Türkçe varsaymaz: mevcut ayardan ya da sistemden alır.
. "$(dirname -- "$0")/lib.sh"
command -v lua >/dev/null || exit 77
fake Hyprland
fake starship
fake localectl 'printf "   X11 Layout: de\n  X11 Variant: nodeadkeys\n"'
layout() { # kurulu input.lua'nın Hyprland'e verdiği düzen
    (cd "$XDG_CONFIG_HOME/hypr" && lua -e '
hl = { gesture = function() end, config = function(c) print(c.input.kb_layout .. " " .. (c.input.kb_variant or "")) end }
package.path = "./?.lua;" .. package.path
dofile("input.lua")')
}
"$REPO/scripts/install.sh" --no-deps </dev/null >/dev/null
[[ $(layout) == "de nodeadkeys" ]] || fail "sistem düzeni alınmadı: $(layout)"
echo 'return { layout = "us", variant = "" }' >"$XDG_CONFIG_HOME/hypr/keyboard.lua"
"$REPO/scripts/install.sh" --no-deps </dev/null >/dev/null
[[ $(layout) == "us " ]] || fail "ikinci kurulum seçimi ezdi: $(layout)"

# Eski kurulumda elle değiştirilmiş input.lua korunur.
rm "$XDG_CONFIG_HOME/hypr/keyboard.lua"
printf 'hl.config({ input = {\n        kb_layout    = "fr",\n} })\n' >"$XDG_CONFIG_HOME/hypr/input.lua"
"$REPO/scripts/install.sh" --no-deps </dev/null >/dev/null
[[ $(layout) == "fr " ]] || fail "eski düzen korunmadı: $(layout)"

# localectl çalışmıyorsa (systemd yok) kurulum yarıda kesilmez.
rm -- "$XDG_CONFIG_HOME/hypr/keyboard.lua" "$XDG_CONFIG_HOME/hypr/input.lua"
fake localectl 'exit 1'
"$REPO/scripts/install.sh" --no-deps </dev/null >/dev/null 2>&1 || fail "localectl yokken kurulum başarısız"
[[ $(layout) == "tr " ]] || fail "varsayılan düzen yok: $(layout)"
finish
