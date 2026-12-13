# Testlerin ortak yardımcıları. Her test geçici bir HOME içinde çalışır; canlı
# sisteme dokunabilecek komutlar sahteleriyle değiştirilir, ekranda bir şey açılmaz.
set -euo pipefail

REPO="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
T="$(mktemp -d)"
LOG="$T/calls.log" # sahte komutların çağrıları
FAILED=0

export HOME="$T/home" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share"
export XDG_STATE_HOME="$T/home/.local/state" XDG_CACHE_HOME="$T/home/.cache" XDG_RUNTIME_DIR="$T/run"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$T/no-bus" DBUS_SYSTEM_BUS_ADDRESS="unix:path=$T/no-bus"
export LANG=C.UTF-8 LOG PATH="$T/bin:$PATH"
unset LC_ALL LC_MESSAGES HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY DISPLAY
mkdir -p "$T/bin" "$HOME" "$XDG_CONFIG_HOME/fanusshell" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
: >"$LOG"
trap 'rm -rf -- "$T"' EXIT

# Sahte komut: fake <ad> [gövde]. Her çağrı $LOG'a yazılır.
fake() {
    printf '#!/usr/bin/env bash\necho "%s $*" >>"$LOG"\n%s\n' "$1" "${2:-}" >"$T/bin/$1"
    chmod +x "$T/bin/$1"
}
for c in systemctl hyprctl notify-send pkill sudo; do fake "$c"; done

fail() {
    echo "    FAIL: $*" >&2
    FAILED=1
}
logged() { grep -qE -- "$1" "$LOG" || fail "beklenen çağrı yok: $1"; }
not_logged() { ! grep -qE -- "$1" "$LOG" || fail "olmaması gereken çağrı: $1"; }
finish() { exit "$FAILED"; }

# Quickshell config'ini kopyalayıp tests/qml/<ad>.qml'i pencere açmadan çalıştırır.
run_qml() {
    command -v qs >/dev/null || { echo "    atlandı: quickshell yok"; exit 77; }
    rm -rf -- "$T/shell"
    cp -r -- "$REPO/quickshell/fanusshell" "$T/shell"
    cp -- "$REPO/tests/qml/$1.qml" "$T/shell/test.qml"
    cp -- "$REPO/tests/qml/Check.js" "$T/shell/"
    local out
    out="$(QT_QPA_PLATFORM=offscreen timeout 40 qs -p "$T/shell/test.qml" 2>&1)" || true
    if ! grep -q "TEST-DONE" <<<"$out" || grep -q "TEST-FAIL" <<<"$out"; then
        fail "$1.qml"
        grep -E "TEST-|ERROR|caused by|TypeError|ReferenceError" <<<"$out" | head -15 >&2
    fi
}
