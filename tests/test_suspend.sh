# hypridle yoksa uyumadan önce kilitlenmeli; kısayol da menü de aynı yolu kullanmalı.
. "$(dirname -- "$0")/lib.sh"
mkdir -p "$HOME/.local/bin"
printf '#!/bin/sh\necho "fanusshell $*" >>"$LOG"\n' >"$HOME/.local/bin/fanusshell"
chmod +x "$HOME/.local/bin/fanusshell"

fake pidof 'exit 1'
"$REPO/scripts/fanusshell" suspend
logged '^fanusshell lock'
[[ $(grep -nE '^(fanusshell lock|systemctl suspend)' "$LOG" | cut -d: -f2 | head -1) == fanusshell* ]] || fail "önce kilitlenmeli"
logged '^systemctl suspend'

: >"$LOG"
fake pidof 'exit 0'
"$REPO/scripts/fanusshell" suspend
not_logged '^fanusshell lock'
logged '^systemctl suspend'

! grep -q '"systemctl suspend"' "$REPO/hypr/keybinds.lua" || fail "kısayol doğrudan uyutuyor"
grep -q 'fanusshell\\" suspend' "$REPO/quickshell/fanusshell/modules/powermenu/PowerMenu.qml" || fail "güç menüsü ortak yolu kullanmıyor"
finish
