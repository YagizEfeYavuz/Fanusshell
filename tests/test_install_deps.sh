# Gerekli programlar eksikse kurulum hiçbir şeye dokunmadan, eksikleri adıyla söyleyerek durur.
. "$(dirname -- "$0")/lib.sh"
# Yalnızca kabuk ve temel araçlar: rsync ve Hyprland yok.
only="$T/only"
mkdir -p "$only"
for c in bash env cat dirname readlink; do ln -s -- "$(command -v "$c")" "$only/$c"; done
if out="$(PATH="$only" "$REPO/scripts/install.sh" --no-deps </dev/null 2>&1)"; then
    fail "eksik programlarla kurulum başarılı göründü"
fi
grep -q rsync <<<"$out" || fail "eksik rsync söylenmedi: $out"
grep -q starship <<<"$out" || fail "eksik starship söylenmedi: $out"
grep -q Hyprland <<<"$out" || fail "eksik Hyprland söylenmedi: $out"
grep -q "command not found" <<<"$out" && fail "eksikler önceden denetlenmedi: $out"
[[ ! -e $XDG_CONFIG_HOME/quickshell && ! -e $XDG_CONFIG_HOME/hypr ]] || fail "eksik programlarla dosya kopyalandı"
finish
