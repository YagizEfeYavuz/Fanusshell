#!/usr/bin/env bash
# Duvar kağıdını ayarlar ve Material You renklerini ondan yeniden üretir.
#
#   wallpaper.sh /yol/resim.png   bu resmi kullan
#   wallpaper.sh random [klasör]  klasörden rastgele seç (~/Pictures/Wallpapers)
#   wallpaper.sh restore          son kullanılanı geri getir (autostart bunu çağırır)
set -euo pipefail

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fishy"
CURRENT="$STATE/current-wallpaper"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
mkdir -p "$STATE"

die() {
    echo "fishy wallpaper: $*" >&2
    command -v notify-send >/dev/null && notify-send "Fishy" "$*" || true
    exit 1
}

restore=0
case "${1:-}" in
    random)
        dir="${2:-$HOME/Pictures/Wallpapers}"
        img="$(find "$dir" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | shuf -n1)"
        [[ -n $img ]] || die "$dir içinde resim yok"
        ;;
    restore)
        restore=1
        if [[ -e $CURRENT ]]; then
            img="$(readlink -f -- "$CURRENT")"
        elif [[ -f $HOME/.config/background.png ]]; then
            img="$HOME/.config/background.png"
        else
            exit 0
        fi
        ;;
    "") die "kullanım: fishy wallpaper <dosya|random|restore>" ;;
    *) img="$1" ;;
esac
[[ -f $img ]] || die "dosya yok: $img"
img="$(readlink -f -- "$img")"

# --- 1. Duvar kağıdını çiz (awww = swww'nin yeni adı) ---
set_with_swww() { # $1 = istemci adı: awww veya swww
    if ! "$1" query >/dev/null 2>&1; then
        "$1-daemon" >/dev/null 2>&1 &
        disown
        for _ in {1..50}; do
            "$1" query >/dev/null 2>&1 && break
            sleep 0.1
        done
    fi
    "$1" img "$img" --transition-type center --transition-fps 60
}

if command -v awww >/dev/null; then
    set_with_swww awww
elif command -v swww >/dev/null; then
    set_with_swww swww
elif command -v hyprpaper >/dev/null; then
    # IPC yerine küçük bir config yazıp yeniden başlatmak her sürümde aynı davranır.
    printf 'splash = false\nwallpaper {\n    monitor =\n    path = %s\n    fit_mode = cover\n}\n' \
        "$img" >"$STATE/hyprpaper.conf"
    pkill -x hyprpaper 2>/dev/null || true
    hyprpaper -c "$STATE/hyprpaper.conf" >/dev/null 2>&1 &
    disown
else
    echo "Uyarı: awww/swww/hyprpaper yok; yalnızca renkler güncellenecek." >&2
fi

ln -sfn -- "$img" "$CURRENT"
printf '$wallpaper = %s\n' "$img" >"$CONFIG/hyprlock-wallpaper.conf" # kilit ekranı

# --- 2. Renkleri üret ---
if ! command -v matugen >/dev/null; then
    ((restore)) && exit 0
    die "matugen kurulu değil: sudo pacman -S matugen"
fi
# --source-color-index 0: birden çok aday renk çıkınca soru sormasın.
matugen image "$img" -c "$CONFIG/matugen/config.toml" -m dark --source-color-index 0 -q

# --- 3. Tetikle ---
# Quickshell colors.json'u kendisi izler; Hyprland'e yeniden yükle diyoruz.
[[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] && hyprctl reload >/dev/null
echo "Tema güncellendi: $img"
