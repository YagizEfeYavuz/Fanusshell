# İngilizce arayüzde Türkçe yazı kalmamalı.
. "$(dirname -- "$0")/lib.sh"
echo en >"$XDG_CONFIG_HOME/fanusshell/lang"
turkish='ç|ğ|ı|ş|ö|ü|Ç|Ğ|İ|Ş|Ö|Ü|Yedek|Eski|kullan|Canlı|Kurul|Hata'
english() { # $1 = açıklama, $2 = çıktı
    ! grep -qE "$turkish" <<<"$2" || fail "$1 Türkçe yazdı: $(grep -E "$turkish" <<<"$2" | head -3)"
}

mkdir -p "$XDG_CONFIG_HOME/hypr" "$XDG_DATA_HOME/fanusshell-backups"
for i in 1 2 3 4 5; do mkdir "$XDG_DATA_HOME/fanusshell-backups/2000-01-0${i}_00-00-00"; done
english "backup.sh" "$("$REPO/scripts/backup.sh" 2>&1)"
english "look.sh" "$("$REPO/scripts/look.sh" nope 1 2>&1 || true)"
english "sync.sh" "$("$REPO/scripts/sync.sh" 2>&1 || true)"
english "sddm.sh" "$("$REPO/scripts/sddm.sh" preview 2>&1 || true)"

# Betiklerde t() dışında kalan Türkçe echo satırı.
left="$(grep -nE '(echo|die) "' "$REPO"/scripts/*.sh | grep -E "$turkish" | grep -vE '\$\(t |:[0-9]+:[[:space:]]*#' || true)"
[[ -z $left ]] || fail "çevrilmemiş: $left"
left="$(grep -nE '(title|text|label|subtitle)[^/]*"[^"]*(ç|ğ|ı|ş|ö|ü|Ç|Ğ|İ|Ş|Ö|Ü)[^"]*"' -r "$REPO/quickshell" --include='*.qml' | grep -vE 'I18n\.|\bt\(' || true)"
[[ -z $left ]] || fail "çevrilmemiş: $left"
finish
