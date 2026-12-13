#!/usr/bin/env bash
# Animasyonlu kilit ekranı (quickshell/fanusshell/lock.qml).
#   lock.sh           kilitle
#   lock.sh test      kilitle; parola ne olursa olsun 30 sn sonra açılır
#   lock.sh preview   kilitlemeden pencerede göster (Esc kapatır)
# Ekran bir sorun çıkarırsa (çökme, PAM hatası) kilidi hyprlock devralır.
set -uo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

MODE="${1:-}"
case "$MODE" in
    "" | test | preview) ;;
    *)
        echo "$(t "Kullanım: fanusshell lock [test|preview]" "Usage: fanusshell lock [test|preview]")" >&2
        exit 1
        ;;
esac

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fanusshell"
ENTRY="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/fanusshell/lock.qml"

# Zaten kilitliyse ikinci bir kilit açma.
if [[ $MODE != preview ]]; then
    pgrep -x hyprlock >/dev/null && exit 0
    exec 9>"${XDG_RUNTIME_DIR:-/tmp}/fanusshell-lock.lock"
    flock -n 9 || exit 0
fi

# Sahneden alınmış tam kare varsa o, yoksa güncel duvar kağıdı.
wallpaper="$STATE/current-wallpaper"
if [[ -f $STATE/wpe-id ]]; then
    frame="${XDG_CACHE_HOME:-$HOME/.cache}/fanusshell/scene-$(<"$STATE/wpe-id").png"
    [[ -s $frame ]] && wallpaper="$frame"
fi
[[ -e $wallpaper ]] && wallpaper="$(readlink -f -- "$wallpaper")" || wallpaper=""

# Çökme yakalayıcı kapalı: çökerse sıfır olmayan kodla çıksın, hyprlock devralsın.
FANUSSHELL_LOCK_MODE="$MODE" FANUSSHELL_LOCK_WALLPAPER="$wallpaper" QS_DISABLE_CRASH_HANDLER=1 \
    qs -p "$ENTRY"
code=$?

if [[ $code -ne 0 && $MODE != preview ]]; then
    # Kilidi zaten hyprlock devraldıysa ikincisini açma.
    pgrep -x hyprlock >/dev/null && exit 0
    echo "$(t "fanusshell lock: kilit ekranı $code koduyla çıktı, hyprlock başlatılıyor" "fanusshell lock: lock screen exited with code $code, starting hyprlock")" >&2
    exec hyprlock
fi
exit "$code"
