#!/usr/bin/env bash
# Fanusshell geri yükleme.
#
#   restore.sh                      en son yedeğe dön
#   restore.sh 2026-12-13_18-30-00  belirli bir yedeğe dön
#   restore.sh original             Fanusshell kurulmadan önceki ilk hale dön
#   restore.sh --list               yedekleri listele
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BACKUP_ROOT="$DATA_HOME/fanusshell-backups"
ORIGINAL="$DATA_HOME/fanusshell-original"
HERE="$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")"

choice="${1:-latest}"
case "$choice" in
    --list)
        "$HERE/backup.sh" --list
        [[ -d $ORIGINAL ]] && echo "original"
        exit 0
        ;;
    latest)
        choice="$("$HERE/backup.sh" --list | tail -n1)"
        [[ -n $choice ]] || { echo "$(t "Hiç yedek yok." "There are no backups.")" >&2; exit 1; }
        src="$BACKUP_ROOT/$choice"
        ;;
    original) src="$ORIGINAL" ;;
    *) src="$BACKUP_ROOT/$choice" ;;
esac
[[ -d $src ]] || { echo "$(t "Yedek bulunamadı: $choice" "Backup not found: $choice")" >&2; exit 1; }

# Seçilen yedeği önce bir kenara kopyala: hemen aşağıda alınacak güvenlik
# yedeği döndürme sırasında tam da bu yedeği silebilir.
staging="$(mktemp -d)"
trap 'rm -rf -- "$staging"' EXIT
cp -a -- "$src/." "$staging/"

"$HERE/backup.sh" # geri yüklemeyi de geri alabilmek için

for t in hypr quickshell; do
    [[ -d $staging/$t ]] || continue
    mkdir -p "$CONFIG_HOME/$t"
    # Klasörü silip yeniden yaratmak yerine yerinde eşitle.
    rsync -a --delete -- "$staging/$t/" "$CONFIG_HOME/$t/"
done

# Fanusshell öncesine dönülüyorsa kabuk dosyalarındaki starship bloğunu da çıkar.
[[ $choice == original ]] && "$HERE/starship.sh" unwire
echo "$(t "Geri yüklendi: $choice" "Restored: $choice")"
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null && echo "$(t "Hyprland yeniden yüklendi." "Hyprland reloaded.")"
    echo "$(t "Autostart programları için oturumu kapatıp aç." "Log out and back in for autostart programs.")"
fi
