#!/usr/bin/env bash
# Arayüz dili.
#   lang.sh              geçerli dili göster
#   lang.sh tr|en|auto   dili seç (arayüz hemen değişir)
#   lang.sh sync         yalnızca hyprlock yazılarını yenile (install.sh kullanır)
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
FILE="$CONFIG_HOME/fanusshell/lang"
mkdir -p "$CONFIG_HOME/fanusshell"
[[ -e $FILE ]] || echo auto >"$FILE"

case "${1:-}" in
    "")
        echo "$(cat "$FILE") -> $(fanusshell_lang)"
        exit 0
        ;;
    tr | en | auto) echo "$1" >"$FILE" ;;
    sync) ;;
    *)
        echo "$(t "kullanım" "usage"): fanusshell lang [tr|en|auto]" >&2
        exit 1
        ;;
esac

# Yedek kilit ekranı (hyprlock) Quickshell'siz çalışır; yazıları dosyadan okur.
if [[ -d $CONFIG_HOME/hypr ]]; then
    {
        echo "# lang.sh yazar."
        echo "\$locale = $(t tr_TR.UTF-8 C.UTF-8)"
        echo "\$dateformat = $(t "%-d %B %A" "%A, %B %-d")"
        echo "\$placeholder = $(t "Parola" "Password")"
        echo "\$failtext = $(t "Parola yanlış. Tekrar dene." "Wrong password. Try again.")"
    } >"$CONFIG_HOME/hypr/hyprlock-lang.conf"
fi
[[ ${1:-} == sync ]] || echo "$(t "Dil: Türkçe" "Language: English")"
