#!/usr/bin/env bash
# Ekran görüntüsü ve ekran kaydı.
#   capture.sh shot region|screen     bölge: panoya · ekran: ~/Pictures/Screenshots
#   capture.sh record region|screen   kaydı başlat; kayıt sürerken her çağrı durdurur
#   capture.sh record stop|status
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

RUN="${XDG_RUNTIME_DIR:-/tmp}"
PIDFILE="$RUN/fanusshell-record" # "<pid> <dosya>"

usage() {
    echo "$(t "kullanım" "usage"): fanusshell shot region|screen · fanusshell record [region|screen|stop|status]" >&2
    exit 1
}

notify() { notify-send -a Fanusshell "$@" 2>/dev/null || true; }

die() {
    echo "$*" >&2
    notify "$*"
    exit 1
}

shot() {
    case "$1" in
        region)
            local geo file
            geo="$(slurp)" || exit 0 # seçim iptal edildi
            # Her görüntüye ayrı ad: bildirim eski önizlemeyi göstermesin.
            rm -f -- "$RUN"/fanusshell-shot-*.png
            file="$RUN/fanusshell-shot-$(date +%s%N).png"
            grim -g "$geo" "$file"
            wl-copy --type image/png <"$file"
            notify -h "string:image-path:$file" "$(t "Ekran görüntüsü" "Screenshot")" "$(t "Panoya kopyalandı" "Copied to the clipboard")"
            ;;
        screen)
            local dir="$HOME/Pictures/Screenshots" file
            mkdir -p "$dir"
            file="$dir/$(date +%F_%H-%M-%S).png"
            grim "$file"
            notify -h "string:image-path:$file" "$(t "Ekran görüntüsü kaydedildi" "Screenshot saved")" "$file"
            ;;
        *) usage ;;
    esac
}

recording() { # kayıt sürüyorsa pid ve dosyayı yazar
    local pid file
    [[ -f $PIDFILE ]] && read -r pid file <"$PIDFILE" || return 1
    # pid başka bir programa geçmiş olabilir.
    [[ $(tr '\0' ' ' 2>/dev/null <"/proc/$pid/cmdline") == *wf-recorder* ]] || return 1
    echo "$pid $file"
}

stop_record() {
    local pid file
    read -r pid file < <(recording) || return 0
    kill -INT "$pid"
    for _ in {1..100}; do
        recording >/dev/null || break
        sleep 0.1
    done
    rm -f -- "$PIDFILE"
    notify "$(t "Ekran kaydı kaydedildi" "Screen recording saved")" "$file"
}

start_record() {
    command -v wf-recorder >/dev/null ||
        die "$(t "wf-recorder kurulu değil: sudo pacman -S wf-recorder" "wf-recorder is not installed: sudo pacman -S wf-recorder")"
    local args=() dir="$HOME/Videos/Recordings" file pid
    case "$1" in
        region)
            local geo x y w h
            geo="$(slurp)" || exit 0
            IFS=', x' read -r x y w h <<<"$geo"
            # Video kodlayıcı tek sayılı boyut kabul etmez.
            args=(-g "$x,$y $((w - w % 2))x$((h - h % 2))")
            ;;
        screen) args=(-o "$(hyprctl monitors -j | jq -r 'first(.[] | select(.focused)).name')") ;;
    esac
    mkdir -p "$dir"
    file="$dir/$(date +%F_%H-%M-%S).mp4"
    # Uyarı kayda girmesin: balon kapandıktan sonra başla.
    notify -t 1200 "$(t "Ekran kaydı başlıyor" "Screen recording starting")" \
        "$(t "Durdurmak için aynı kısayola bas" "Press the same shortcut to stop")"
    sleep 1.8
    # set -m: arka plandaki süreç SIGINT'i yok saymasın (durdurma onunla).
    set -m
    wf-recorder "${args[@]}" -f "$file" >"$RUN/fanusshell-record.log" 2>&1 9>&- &
    pid=$!
    disown
    set +m
    sleep 0.3
    kill -0 "$pid" 2>/dev/null ||
        die "$(t "Ekran kaydı başlamadı (ayrıntı: $RUN/fanusshell-record.log)" "Recording did not start (see $RUN/fanusshell-record.log)")"
    echo "$pid $file" >"$PIDFILE"
}

record() {
    case "$1" in
        status)
            recording >/dev/null && echo recording || echo idle
            return
            ;;
        region | screen | stop) ;;
        *) usage ;;
    esac
    # Seçim açıkken ikinci bir kayıt başlamasın.
    exec 9>"$RUN/fanusshell-record.lock"
    flock -n 9 || exit 0
    if recording >/dev/null || [[ $1 == stop ]]; then
        stop_record
    else
        start_record "$1"
    fi
}

case "${1:-}" in
    shot) shot "${2:-region}" ;;
    record) record "${2:-screen}" ;;
    *) usage ;;
esac
