#!/usr/bin/env bash
# Fanusshell yedekleme: Fanusshell'in dokunduğu config klasörlerinin zaman damgalı
# kopyasını alır ve yalnızca en yeni 5 yedeği saklar.
#
#   backup.sh            yeni yedek al
#   backup.sh --list     yedekleri listele
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}/fanusshell-backups"
KEEP=5
# Fanusshell yalnızca bu iki config klasörüne yazar (matugen ayarları hypr/matugen altında).
TARGETS=(hypr quickshell)
# Yalnızca bu desene uyan klasörler "yedek" sayılır; döndürme başka hiçbir şeyi silmez.
STAMP_RE='^[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}$'

list_backups() { # eskiden yeniye
    [[ -d $BACKUP_ROOT ]] || return 0
    find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' |
        { grep -E "$STAMP_RE" || true; } | sort
}

if [[ ${1:-} == --list ]]; then
    list_backups
    exit 0
fi

found=0
for t in "${TARGETS[@]}"; do
    [[ -e $CONFIG_HOME/$t ]] && found=1
done
if ((found == 0)); then
    echo "$(t "Yedeklenecek config yok, atlanıyor." "No config to back up, skipping.")"
    exit 0
fi

mkdir -p "$BACKUP_ROOT"
chmod 700 "$BACKUP_ROOT"

stamp="$(date +%Y-%m-%d_%H-%M-%S)"
while [[ -e $BACKUP_ROOT/$stamp ]]; do
    sleep 1
    stamp="$(date +%Y-%m-%d_%H-%M-%S)"
done

# Önce geçici klasöre kopyala, bitince yeniden adlandır:
# yarıda kesilen bir yedek asla geçerli yedek gibi görünmez.
partial="$BACKUP_ROOT/.partial-$stamp-$$"
trap 'rm -rf -- "$partial"' EXIT
mkdir -p "$partial"

for t in "${TARGETS[@]}"; do
    # -a: izinleri, zaman damgalarını ve sembolik bağları olduğu gibi korur.
    [[ -e $CONFIG_HOME/$t ]] && cp -a -- "$CONFIG_HOME/$t" "$partial/$t"
done
mv -- "$partial" "$BACKUP_ROOT/$stamp"
echo "$(t "Yedek alındı: $BACKUP_ROOT/$stamp" "Backup saved: $BACKUP_ROOT/$stamp")"

# Döndürme: en eski fazlalıkları sil.
mapfile -t all < <(list_backups)
excess=$((${#all[@]} - KEEP))
for ((i = 0; i < excess; i++)); do
    rm -rf -- "${BACKUP_ROOT:?}/${all[i]}"
    echo "$(t "Eski yedek silindi: ${all[i]}" "Removed old backup: ${all[i]}")"
done
