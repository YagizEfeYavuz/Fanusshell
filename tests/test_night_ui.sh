# Arayüzün gece ışığı durumu betikle aynı kalmalı.
. "$(dirname -- "$0")/lib.sh"
fake hyprsunset
fake pgrep 'exit 1'
mkdir -p "$HOME/.local/bin"
ln -s "$REPO/scripts/fanusshell" "$HOME/.local/bin/fanusshell"
run_qml night_ui
logged '^hyprsunset -t 4000'
logged '^hyprsunset -t 3000'
finish
