# Ayarlar'daki duvar kağıdı listesi Wallpaper Engine sahnelerini Steam'in iki yolunda da bulur,
# iki yol aynı klasörü gösteriyorsa sahneyi bir kez listeler.
. "$(dirname -- "$0")/lib.sh"
wp="$REPO/scripts/wallpaper.sh"
scene() { # $1 = Steam kökü, $2 = workshop id
    local d="$HOME/$1/steamapps/workshop/content/431960/$2"
    mkdir -p "$d"
    printf '{"title":"Scene %s"}' "$2" >"$d/project.json"
    : >"$d/preview.jpg"
}
ids() { "$wp" list | jq -r '[.[] | select(.kind == "wpe") | .id] | sort | join(" ")'; }

# Steam yalnızca ~/.steam/steam altında.
scene .steam/steam 111
[[ $(ids) == 111 ]] || fail "~/.steam/steam altındaki sahne listelenmedi: $(ids)"

# ~/.steam/steam -> ~/.local/share/Steam (Arch'ta olağan): her sahne bir kez.
rm -rf -- "$HOME/.steam"
scene .local/share/Steam 222
mkdir -p "$HOME/.steam"
ln -s -- "$HOME/.local/share/Steam" "$HOME/.steam/steam"
[[ $(ids) == 222 ]] || fail "aynı klasör iki kez listelendi: $(ids)"
finish
