# Kabuk, dosyalar kopyalanırken yarım haliyle yeniden yüklenebiliyor ("X is not a
# type"). Kurulum bitince shell.qml dokunularak tam hali bir kez daha yüklenmeli.
. "$(dirname -- "$0")/lib.sh"
command -v rsync >/dev/null || { echo "    atlandı: rsync yok"; exit 77; }
fake Hyprland
fake starship
fake qs
export HYPRLAND_INSTANCE_SIGNATURE=test
touch "$T/start"
sleep 0.1
"$REPO/scripts/install.sh" --no-deps </dev/null >/dev/null
[[ $XDG_CONFIG_HOME/quickshell/fanusshell/shell.qml -nt $T/start ]] || fail "shell.qml yeniden yükleme için dokunulmadı"
grep -q "starship init bash" "$HOME/.bashrc" || fail "kurulum starship bloğunu .bashrc'e eklemedi"
# Terminal yokken ve bayraksız: soru sorulmaz, paket yöneticisi çağrılmaz, kurulum yine de biter.
"$REPO/scripts/install.sh" </dev/null >/dev/null 2>"$T/err" || fail "bayraksız, terminalsiz kurulum başarısız: $(cat "$T/err")"
finish
