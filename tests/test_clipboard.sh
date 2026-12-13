# Silinen pano kayıtlarının görsel önizlemesi diskte kalmamalı.
. "$(dirname -- "$0")/lib.sh"
fake cliphist 'cat >/dev/null 2>&1 || true'
dir="$XDG_RUNTIME_DIR/fanusshell-clip"
mkdir -p "$dir"
touch "$dir/1" "$dir/2"
run_qml clip_remove
[[ ! -e $dir/1 ]] || fail "silinen kaydın önizlemesi duruyor"
[[ -e $dir/2 ]] || fail "diğer kaydın önizlemesi de silinmiş"
run_qml clip_wipe
[[ ! -e $dir/2 ]] || fail "tümünü sil sonrası önizleme duruyor"
logged '^cliphist wipe'
finish
