. "$(dirname -- "$0")/lib.sh"
run_qml battery
n=$(grep -c '^notify-send ' "$LOG" || true)
((n == 3)) || fail "3 uyarı beklenirdi, $n geldi: $(cat "$LOG")"
[[ $(grep -c -- '-u critical' "$LOG") == 1 ]] || fail "yalnızca %10 uyarısı acil olmalı"
logged -- "-i glyph:battery_alert"
finish
