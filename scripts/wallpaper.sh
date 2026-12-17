#!/usr/bin/env bash
# Duvar kağıdını ayarlar ve Material You renklerini ondan yeniden üretir.
#
#   wallpaper.sh /yol/resim.png   bu resmi kullan
#   wallpaper.sh random [klasör]  klasörden rastgele seç (~/Pictures/Wallpapers)
#   wallpaper.sh wpe <workshop-id>  Wallpaper Engine sahnesi (linux-wallpaperengine);
#                                 renkler sahnenin önizleme resminden üretilir
#   wallpaper.sh restore          son kullanılanı geri getir (autostart bunu çağırır)
#   wallpaper.sh theme [dark|light <scheme-…>]  renk modunu/stilini göster ya da değiştir
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fanusshell"
CURRENT="$STATE/current-wallpaper"
WPE_STATE="$STATE/wpe-id" # varsa duvar kağıdını Wallpaper Engine çiziyor
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
# install.sh'in kopyaladığı hazır duvar kağıtları; ilk kurulumda varsayılan.
BUNDLED="${XDG_DATA_HOME:-$HOME/.local/share}/fanusshell/wallpapers"
mkdir -p "$STATE"

die() {
    echo "fanusshell wallpaper: $*" >&2
    command -v notify-send >/dev/null && notify-send "Fanusshell" "$*" || true
    exit 1
}

# Steam iki yoldan da kurulu olabilir (çoğu zaman biri öbürüne bağlantıdır).
WORKSHOP_DIRS=("$HOME"/{.local/share/Steam,.steam/steam}/steamapps/workshop/content/431960)

wpe_preview() { # $1 = workshop id -> önizleme resminin yolu
    local w f
    # İlk bulunan yeter.
    for w in "${WORKSHOP_DIRS[@]}"; do
        for f in "$w/$1"/preview.*; do
            [[ -f $f ]] && { printf '%s\n' "$f"; return 0; }
        done
    done
    return 0
}

WPE_PROC='(^|/)linux-wallpaperengine ' # süreç komut satırı deseni

# Canlı duvar kağıdının kare hızı. Menüler takılırsa düşür:
#   echo 15 > ~/.local/state/fanusshell/wpe-fps
wpe_fps() {
    local fps
    fps="$(cat "$STATE/wpe-fps" 2>/dev/null || true)"
    [[ $fps =~ ^[[:digit:]]+$ ]] && echo "$fps" || echo 30
}

stop_wpe() {
    pkill -f "$WPE_PROC" 2>/dev/null || return 0
    pkill -CONT -f "$WPE_PROC" 2>/dev/null || true # duraklatılmışsa sinyali alabilsin
}

start_wpe() { # $1 = workshop id
    # Aynı sahne zaten çalışıyorsa dokunma.
    if ! pgrep -f "${WPE_PROC}.*--bg $1( |\$)" >/dev/null; then
        stop_wpe
        local mon args=()
        while read -r mon; do
            args+=(--screen-root "$mon" --bg "$1" --scaling fill)
        done < <(hyprctl monitors -j | jq -r '.[].name')
        linux-wallpaperengine "${args[@]}" --layer background --fps "$(wpe_fps)" --silent \
            --no-fullscreen-pause >/dev/null 2>&1 &
        disown
    fi
    # İsteğe bağlı: pencere varken motoru duraklatan yardımcı script.
    local pause="$CONFIG/scripts/wpe-auto-pause.py"
    if [[ -x $pause ]] && ! pgrep -f wpe-auto-pause.py >/dev/null; then
        "$pause" >/dev/null 2>&1 &
        disown
    fi
}

use_wpe() { # $1 = workshop id; wpe ve img değişkenlerini ayarlar
    command -v linux-wallpaperengine >/dev/null || die "$(t "linux-wallpaperengine kurulu değil" "linux-wallpaperengine is not installed")"
    img="$(wpe_preview "$1")"
    [[ -n $img ]] || die "$(t "Wallpaper Engine sahnesi bulunamadı: $1" "Wallpaper Engine scene not found: $1")"
    wpe="$1"
}

list() { # ayarlar penceresi için: kullanılabilir duvar kağıtları (JSON)
    local cur_wpe="" cur_img="" w d id preview f
    local -A seen=() # iki Steam yolu aynı klasörse sahne bir kez listelensin
    [[ -f $WPE_STATE ]] && cur_wpe="$(<"$WPE_STATE")"
    [[ -z $cur_wpe && -e $CURRENT ]] && cur_img="$(readlink -f -- "$CURRENT")"
    {
        for w in "${WORKSHOP_DIRS[@]}"; do
            for d in "$w"/*/; do
                id="$(basename -- "$d")"
                [[ $id =~ ^[0-9]+$ && -z ${seen[$id]:-} && -f $d/project.json ]] || continue
                preview="$(wpe_preview "$id")"
                [[ -n $preview ]] || continue
                seen[$id]=1
                jq -c --arg id "$id" --arg preview "$preview" --arg cur "$cur_wpe" \
                    '{kind: "wpe", id: $id, title: (.title // $id), preview: $preview, current: ($id == $cur)}' \
                    "$d/project.json"
            done
        done
        for f in "$HOME"/.config/background.png "$BUNDLED"/*.{png,jpg,jpeg,webp} "$HOME"/Pictures/Wallpapers/*.{png,jpg,jpeg,webp}; do
            [[ -f $f ]] || continue
            jq -cn --arg path "$f" --arg cur "$cur_img" --arg real "$(readlink -f -- "$f")" \
                '{kind: "image", path: $path, title: ($path | split("/") | last), preview: $path, current: ($real == $cur)}'
        done
    } | jq -s .
}

MODE="$(cat "$STATE/theme-mode" 2>/dev/null || echo dark)"
STYLE="$(cat "$STATE/theme-style" 2>/dev/null || echo scheme-tonal-spot)"

restore=0
wpe=""
if [[ ${1:-} == theme ]]; then
    if (($# == 1)); then
        jq -cn --arg mode "$MODE" --arg style "$STYLE" '$ARGS.named'
        exit 0
    fi
    [[ $2 == dark || $2 == light ]] || die "$(t "mod dark ya da light olmalı" "mode must be dark or light")"
    [[ ${3:-} =~ ^scheme-[[:lower:]-]+$ ]] || die "$(t "geçersiz renk stili: ${3:-}" "invalid colour style: ${3:-}")"
    MODE="$2" STYLE="$3"
    printf '%s\n' "$MODE" >"$STATE/theme-mode"
    printf '%s\n' "$STYLE" >"$STATE/theme-style"
    set -- restore # aynı duvar kağıdıyla renkleri yeniden üret
fi
case "${1:-}" in
    list)
        list
        exit 0
        ;;
    wpe)
        id="${2:-}"
        [[ -n $id || ! -f $WPE_STATE ]] || id="$(<"$WPE_STATE")"
        [[ $id =~ ^[0-9]+$ ]] || die "$(t "kullanım: fanusshell wallpaper wpe <workshop-id>" "usage: fanusshell wallpaper wpe <workshop-id>")"
        use_wpe "$id"
        ;;
    random)
        dir="${2:-$HOME/Pictures/Wallpapers}"
        img="$(find "$dir" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | shuf -n1)"
        [[ -n $img ]] || die "$(t "$dir içinde resim yok" "no image in $dir")"
        ;;
    restore)
        restore=1
        if [[ -f $WPE_STATE ]]; then
            use_wpe "$(<"$WPE_STATE")"
        elif [[ -e $CURRENT ]]; then
            img="$(readlink -f -- "$CURRENT")"
        elif [[ -f $HOME/.config/background.png ]]; then
            img="$HOME/.config/background.png"
        elif [[ -f $BUNDLED/default.jpg ]]; then
            img="$BUNDLED/default.jpg" # hiç duvar kağıdı seçilmemiş: hazır olan
        else
            exit 0
        fi
        ;;
    "") die "$(t "kullanım: fanusshell wallpaper <dosya|random|wpe ID|restore>" "usage: fanusshell wallpaper <file|random|wpe ID|restore>")" ;;
    *) img="$1" ;;
esac
[[ -f $img ]] || die "$(t "dosya yok: $img" "no such file: $img")"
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

if [[ -n $wpe ]]; then
    # Wallpaper Engine çiziyor: başka duvar kağıdı programı çalışmasın.
    for w in awww swww; do
        if command -v "$w" >/dev/null; then "$w" kill >/dev/null 2>&1 || true; fi
    done
    pkill -x hyprpaper 2>/dev/null || true
    printf '%s\n' "$wpe" >"$WPE_STATE"
    start_wpe "$wpe"
    draw=none
else
    # Düz resme dönülüyor.
    rm -f -- "$WPE_STATE"
    stop_wpe
    draw=image
fi

if [[ $draw == none ]]; then
    :
elif command -v awww >/dev/null; then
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
    echo "$(t "Uyarı: awww/swww/hyprpaper yok; yalnızca renkler güncellenecek." "Warning: no awww/swww/hyprpaper; only colours will change.")" >&2
fi

ln -sfn -- "$img" "$CURRENT"
# Kilit ekranı: sahne için daha önce alınmış tam kare varsa (bkz. sddm.sh) onu kullan.
lock_img="$img"
frame="${XDG_CACHE_HOME:-$HOME/.cache}/fanusshell/scene-$wpe.png"
[[ -n $wpe && -s $frame ]] && lock_img="$frame"
printf '$wallpaper = %s\n' "$lock_img" >"$CONFIG/hyprlock-wallpaper.conf"

# --- 2. Renkleri üret ---
if ! command -v matugen >/dev/null; then
    ((restore)) && exit 0
    die "$(t "matugen kurulu değil: sudo pacman -S matugen" "matugen is not installed: sudo pacman -S matugen")"
fi
# --source-color-index 0: birden çok aday renk çıkınca soru sormasın.
matugen image "$img" -c "$CONFIG/matugen/config.toml" -m "$MODE" -t "$STYLE" --source-color-index 0 -q

# --- 3. Tetikle ---
# Quickshell colors.json'u kendisi izler; Hyprland'e yeniden yükle diyoruz.
[[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] && hyprctl reload >/dev/null
echo "$(t "Tema güncellendi: $img" "Theme updated: $img")"
