# Hızlı ayarlardaki kayıt karosu gerçek durumu göstermeli.
. "$(dirname -- "$0")/lib.sh"
fake wf-recorder 'trap "exit 0" INT
for ((i = 0; i < 200; i++)); do sleep 0.1; done'
fake hyprctl 'echo "[{\"name\":\"eDP-1\",\"focused\":true}]"'
mkdir -p "$HOME/.local/bin"
ln -s "$REPO/scripts/fanusshell" "$HOME/.local/bin/fanusshell"
run_qml recorder_ui
logged '^wf-recorder -o eDP-1'
finish
