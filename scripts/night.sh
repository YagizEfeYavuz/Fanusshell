#!/usr/bin/env bash
# Gece ışığı (hyprsunset): ekranı sıcak renge çeker.
#   night.sh on|off|toggle
#   night.sh temp <1000-6500>   sıcaklığı seç (düşük = daha sarı)
#   night.sh restore            açık bırakıldıysa yeniden başlat (autostart)
#   night.sh status             "on|off <sıcaklık> <hyprsunset kurulu mu: 1|0>"
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fanusshell"
FILE="$STATE/night-light"
state=off temp=4000
[[ -f $FILE ]] && read -r state temp <"$FILE"

save() {
    mkdir -p "$STATE"
    echo "$state $temp" >"$FILE"
}

stop() {
    pkill -x hyprsunset 2>/dev/null || return 0
    # Eskisi ekranı bırakmadan yenisi başlayamaz.
    for _ in {1..20}; do
        pgrep -x hyprsunset >/dev/null || return 0
        sleep 0.1
    done
}

start() {
    if ! command -v hyprsunset >/dev/null; then
        local msg
        msg="$(t "hyprsunset kurulu değil: sudo pacman -S hyprsunset" "hyprsunset is not installed: sudo pacman -S hyprsunset")"
        echo "$msg" >&2
        notify-send -a Fanusshell "$msg" 2>/dev/null || true
        exit 1
    fi
    stop
    setsid -f hyprsunset -t "$temp" >/dev/null 2>&1
}

case "${1:-status}" in
    on) start && state=on && save ;;
    off) stop && state=off && save ;;
    toggle) exec "$0" "$([[ $state == on ]] && echo off || echo on)" ;;
    temp)
        [[ ${2:-} =~ ^[[:digit:]]{4}$ ]] && ((10#$2 >= 1000 && 10#$2 <= 6500)) ||
            { echo "$(t "sıcaklık 1000-6500 arasında olmalı" "temperature must be between 1000 and 6500")" >&2; exit 1; }
        temp="$2"
        [[ $state == off ]] || start
        save
        ;;
    restore) [[ $state == off ]] || start ;;
    status) echo "$state $temp $(command -v hyprsunset >/dev/null && echo 1 || echo 0)" ;;
    *)
        echo "$(t "kullanım" "usage"): fanusshell night [on|off|toggle|temp K|status]" >&2
        exit 1
        ;;
esac
