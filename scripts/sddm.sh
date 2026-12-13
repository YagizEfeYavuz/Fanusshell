#!/usr/bin/env bash
# Fanusshell SDDM teması: güncel renkleri ve duvar kağıdını temaya gömüp
# önizler, kurar ya da kaldırır.
#   sddm.sh preview   pencerede dene (root gerekmez)
#   sddm.sh install   kur ve etkinleştir (sudo ister)
#   sddm.sh remove    kaldır; önceki SDDM teması geri gelir (sudo ister)
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

REPO="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fanusshell"
STAGE="${XDG_CACHE_HOME:-$HOME/.cache}/fanusshell-sddm"
THEME_DIR=/usr/share/sddm/themes/fanusshell
# Alfabetik olarak sona kalır; mevcut ayar dosyalarına dokunmadan onları geçer.
CONF=/etc/sddm.conf.d/zz-fanusshell.conf

die() {
    echo "$(t "Hata: $*" "Error: $*")" >&2
    exit 1
}

# Wallpaper Engine sahnesinden ekran çözünürlüğünde tek kare alır
# (Steam'in önizleme resmi kare ve küçük).
render_scene() {
    local out="$1" id size pid cache
    id="$(cat "$STATE/wpe-id" 2>/dev/null)" || return 1
    cache="${XDG_CACHE_HOME:-$HOME/.cache}/fanusshell/scene-$id.png"
    [[ -s $cache ]] && { cp -- "$cache" "$out"; return 0; }
    command -v linux-wallpaperengine >/dev/null || return 1
    size="$(hyprctl monitors -j 2>/dev/null | jq -r '.[0] | "\(.width)x\(.height)"')" || size=1920x1080
    echo "$(t "==> Duvar kağıdı sahnesinden kare alınıyor (kısa süre bir pencere açılır)" "==> Grabbing a frame from the wallpaper scene (a window opens briefly)")"
    linux-wallpaperengine --window "0x0x$size" --silent --screenshot "$out" \
        --screenshot-delay 90 "$id" >/dev/null 2>&1 &
    pid=$!
    for _ in $(seq 40); do
        [[ -s $out ]] && break
        sleep 0.5
    done
    sleep 1
    kill "$pid" 2>/dev/null || true
    kill -CONT "$pid" 2>/dev/null || true # duraklatıldıysa sinyali alabilsin
    wait "$pid" 2>/dev/null || true
    [[ -s $out ]] || return 1
    mkdir -p -- "$(dirname -- "$cache")"
    cp -- "$out" "$cache"
}

build() {
    [[ -f $STATE/colors.json ]] || die "$(t "renk dosyası yok; önce: fanusshell wallpaper <resim>" "no colour file; first run: fanusshell wallpaper <image>")"

    rm -rf -- "$STAGE"
    mkdir -p -- "$STAGE"
    cp -- "$REPO"/sddm/fanusshell/* "$STAGE"/

    local background=""
    if render_scene "$STAGE/background.png"; then
        background=background.png
    elif [[ -e $STATE/current-wallpaper ]]; then
        cp -L -- "$STATE/current-wallpaper" "$STAGE/background.img"
        background=background.img
    fi

    {
        echo "[General]"
        echo "background=$background"
        jq -r '"primary=\(.primary)",
               "onPrimary=\(.on_primary)",
               "surface=\(.surface)",
               "onSurface=\(.on_surface)",
               "onSurfaceVariant=\(.on_surface_variant)",
               "secondaryContainer=\(.secondary_container)",
               "onSecondaryContainer=\(.on_secondary_container)",
               "error=\(.error)"' "$STATE/colors.json"
        echo "lang=$(fanusshell_lang)"
    } >"$STAGE/theme.conf.user"
}

case "${1:-}" in
    preview)
        build
        exec sddm-greeter-qt6 --test-mode --theme "$STAGE"
        ;;
    install)
        [[ $EUID -ne 0 ]] || die "$(t "sudo ile çağırma; gerekince betik kendisi ister" "do not run with sudo; the script asks when it needs it")"
        build
        echo "$(t "==> Kuruluyor: $THEME_DIR" "==> Installing: $THEME_DIR")"
        sudo sh -ec '
            rm -rf -- "$2"
            mkdir -p -- "$2" "$(dirname -- "$3")"
            cp -- "$1"/* "$2"/
            chmod -R u=rwX,go=rX "$2"
            printf "# Fanusshell: scripts/sddm.sh remove ile silinir.\n[Theme]\nCurrent=fanusshell\n" >"$3"
        ' sh "$STAGE" "$THEME_DIR" "$CONF"
        echo "$(t "Bitti. Bir sonraki giriş ekranında görünür." "Done. It shows up on the next login screen.")"
        echo "$(t "Geri almak için: $REPO/scripts/sddm.sh remove" "To undo: $REPO/scripts/sddm.sh remove")"
        ;;
    remove)
        sudo rm -rf -- "$THEME_DIR" "$CONF"
        echo "$(t "Kaldırıldı; önceki SDDM teması geri döndü." "Removed; your previous SDDM theme is back.")"
        ;;
    *)
        echo "$(t "Kullanım: fanusshell sddm preview|install|remove" "Usage: fanusshell sddm preview|install|remove")" >&2
        exit 1
        ;;
esac
