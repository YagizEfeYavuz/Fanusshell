#!/usr/bin/env bash
# Ayarlar penceresinin "pencere stili" kısmı.
#   look.sh                 geçerli değerleri JSON olarak yaz
#   look.sh <ayar> <değer>  kaydet (~/.config/hypr/look.lua) ve uygula
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"
FILE="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/look.lua"

opt() { hyprctl getoption -j "$1"; }

if (($# == 0)); then
    jq -n \
        --argjson rounding "$(opt decoration:rounding | jq .int)" \
        --argjson gaps_out "$(opt general:gaps_out | jq '.css | split(" ")[0] | tonumber')" \
        --argjson gaps_in "$(opt general:gaps_in | jq '.css | split(" ")[0] | tonumber')" \
        --argjson border_size "$(opt general:border_size | jq .int)" \
        --argjson blur "$(opt decoration:blur:enabled | jq '.bool // (.int == 1)')" \
        --argjson animations "$(opt animations:enabled | jq '.bool // (.int == 1)')" \
        '$ARGS.named'
    exit 0
fi

key="$1" value="${2:-}"
# look.lua Lua kodu olarak çalışır: yalnızca bilinen anahtar ve güvenli değer yaz.
case "$key" in
    rounding | gaps_out | gaps_in | border_size) [[ $value =~ ^[0-9]{1,2}$ ]] ;;
    blur | animations) [[ $value == true || $value == false ]] ;;
    *) false ;;
esac || { echo "$(t "kullanım: fanusshell look [ayar değer]" "usage: fanusshell look [key value]")" >&2; exit 1; }

declare -A settings=()
if [[ -f $FILE ]]; then
    while read -r k v; do settings[$k]="$v"; done \
        < <(sed -nE 's/^    ([[:lower:]_]+) = ([[:lower:][:digit:]]+),$/\1 \2/p' "$FILE")
fi
settings[$key]="$value"
{
    echo "-- $(t "Ayarlar penceresi yazar; silersen Fanusshell varsayılanlarına dönülür." "Written by Settings; delete it to get the Fanusshell defaults back.")"
    echo "return {"
    for k in "${!settings[@]}"; do printf '    %s = %s,\n' "$k" "${settings[$k]}"; done
    echo "}"
} >"$FILE"
hyprctl reload >/dev/null
