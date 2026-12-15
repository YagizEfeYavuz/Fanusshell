# İlk kurulumda hiç duvar kağıdı seçilmemişse hazır olan kullanılır; seçileni ezmez.
. "$(dirname -- "$0")/lib.sh"
for c in awww matugen; do fake "$c"; done
mkdir -p "$XDG_CONFIG_HOME/hypr/matugen" "$XDG_DATA_HOME/fanusshell/wallpapers"
bundled="$XDG_DATA_HOME/fanusshell/wallpapers/default.jpg"
cp -- "$REPO/wallpapers/default.jpg" "$bundled"
wp="$REPO/scripts/wallpaper.sh"

# 1. Hiçbir şey seçilmemiş: hazır duvar kağıdı çizilir, renkler ondan üretilir.
"$wp" restore >/dev/null 2>&1 || fail "restore başarısız"
logged "^awww img $bundled"
logged "^matugen image $bundled"
[[ $(readlink -f "$XDG_STATE_HOME/fanusshell/current-wallpaper") == "$bundled" ]] || fail "seçim kaydedilmedi"

# 2. Kullanıcı kendi resmini seçti: restore onu korur.
: >"$LOG"
mine="$T/mine.png"
cp -- "$bundled" "$mine"
"$wp" "$mine" >/dev/null 2>&1 || fail "kendi resmi uygulanamadı"
: >"$LOG"
"$wp" restore >/dev/null 2>&1 || fail "restore başarısız (2)"
logged "^awww img $mine"
not_logged "default.jpg"

# 3. Hazır duvar kağıdı ayarlar listesinde görünür.
"$wp" list | jq -e --arg p "$bundled" 'map(.path) | index($p) != null' >/dev/null || fail "liste hazır duvar kağıdını içermiyor"

# 4. Dosya yoksa (eski kurulum) sessizce çıkar.
rm -f -- "$bundled" "$XDG_STATE_HOME/fanusshell/current-wallpaper"
: >"$LOG"
"$wp" restore >/dev/null 2>&1 || fail "hazır dosya yokken restore hata verdi"
not_logged "^awww img"
finish
