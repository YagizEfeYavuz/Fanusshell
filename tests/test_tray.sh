# Hızlı ayarlardaki "Arka planda" bölümü: gerçek bir tepsi öğesiyle, özel veriyolunda.
. "$(dirname -- "$0")/lib.sh"
command -v dbus-daemon >/dev/null || { echo "    atlandı: dbus yok"; exit 77; }
python3 -c 'from gi.repository import Gio' 2>/dev/null || { echo "    atlandı: python-gobject yok"; exit 77; }

export DBUS_SESSION_BUS_ADDRESS="unix:path=$T/bus"
bus_pid="$(dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" --fork --print-pid)"
python3 "$REPO/tests/fake_tray.py" &
app_pid=$!
trap 'kill "$app_pid" "$bus_pid" 2>/dev/null || true; rm -rf -- "$T"' EXIT

run_qml tray
logged '^tray Activate'
logged '^tray clicked 4'
logged '^tray clicked 5'
finish
