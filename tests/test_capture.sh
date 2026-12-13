. "$(dirname -- "$0")/lib.sh"
fake slurp 'echo "10,20 301x200"'
fake grim 'echo png >"${@: -1}"'
fake wl-copy 'cat >/dev/null'
fake wf-recorder 'trap "exit 0" INT
for ((i = 0; i < 200; i++)); do sleep 0.1; done'
fake hyprctl 'echo "[{\"name\":\"eDP-1\",\"focused\":true}]"'
cap() { "$REPO/scripts/fanusshell" "$@"; }

cap shot region
logged '^grim -g 10,20 301x200'
logged '^wl-copy'
logged '^notify-send .*image-path'
cap shot screen
compgen -G "$HOME/Pictures/Screenshots/*.png" >/dev/null || fail "ekran görüntüsü kaydedilmedi"

: >"$LOG"
fake slurp 'exit 1' # seçim iptal edildi
cap shot region
not_logged '^(grim|notify-send)'
cap record region
not_logged '^wf-recorder'

fake slurp 'echo "10,20 301x201"'
[[ $(cap record status) == idle ]] || fail "başta kayıt yok olmalı"
cap record region
[[ $(cap record status) == recording ]] || fail "kayıt başlamadı"
logged '^wf-recorder -g 10,20 300x200 -f .*/Videos/Recordings/.*\.mp4' # tek sayılar çifte iner
cap record screen # çalışırken her çağrı durdurur
[[ $(cap record status) == idle ]] || fail "kayıt durmadı"
[[ $(grep -c '^wf-recorder ' "$LOG") == 1 ]] || fail "ikinci kayıt başlamış"
cap record screen
logged '^wf-recorder -o eDP-1'
cap record stop
[[ $(cap record status) == idle ]] || fail "stop çalışmadı"
finish
