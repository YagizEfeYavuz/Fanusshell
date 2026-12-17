# Kabuk, dosyalar kopyalanırken yarım haliyle yeniden yüklenebiliyor ("X is not a
# type"). Kurulum bitince shell.qml dokunularak tam hali bir kez daha yüklenmeli.
. "$(dirname -- "$0")/lib.sh"
command -v rsync >/dev/null || { echo "    atlandı: rsync yok"; exit 77; }
fake Hyprland
fake qs
export HYPRLAND_INSTANCE_SIGNATURE=test
touch "$T/start"
sleep 0.1
"$REPO/scripts/install.sh" </dev/null >/dev/null
[[ $XDG_CONFIG_HOME/quickshell/fanusshell/shell.qml -nt $T/start ]] || fail "shell.qml yeniden yükleme için dokunulmadı"
finish
