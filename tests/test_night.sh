. "$(dirname -- "$0")/lib.sh"
fake hyprsunset
fake pgrep 'exit 1'
night() { "$REPO/scripts/fanusshell" night "$@"; }
is() { [[ $(night status) == "$1" ]] || fail "durum '$1' olmalı: $(night status)"; }
wait_log() { for _ in {1..30}; do grep -qE -- "$1" "$LOG" && return; sleep 0.1; done; fail "beklenen çağrı yok: $1"; }

is "off 4000 1"
night on
wait_log '^hyprsunset -t 4000'
is "on 4000 1"
night temp 3000
wait_log '^hyprsunset -t 3000'
is "on 3000 1"
night toggle
is "off 3000 1"
logged '^pkill -x hyprsunset'
: >"$LOG"
night restore
sleep 0.3
not_logged '^hyprsunset' # kapalıyken açılışta başlamaz
night on && : >"$LOG" && night restore
wait_log '^hyprsunset -t 3000'
! night temp 99999 2>/dev/null || fail "geçersiz sıcaklık kabul edildi"
! night temp 'x;rm' 2>/dev/null || fail "geçersiz sıcaklık kabul edildi"
finish
