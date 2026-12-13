#!/usr/bin/env bash
# Uykuya geç. hypridle çalışıyorsa kilidi o açar (hypridle.conf: before_sleep_cmd);
# çalışmıyorsa ekran kilitsiz uyanmasın diye önce burada kilitlenir.
set -euo pipefail
HERE="$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")"

if ! pidof hypridle >/dev/null; then
    "$HOME/.local/bin/fanusshell" lock &
    sleep 1
fi
exec systemctl suspend
