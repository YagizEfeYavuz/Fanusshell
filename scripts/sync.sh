#!/usr/bin/env bash
# ~/.config -> repo. Canlı config üzerinde oynadıktan sonra değişiklikleri
# repoya almak için. user.lua ve matugen'in ürettiği dosyalar alınmaz.
set -euo pipefail

. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

REPO="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
LIVE="$CONFIG_HOME/hypr"

# Kurulu Fanusshell değilse (ör. eski yedeğe dönüldüyse) repoyu ezme.
grep -q '^-- Fanusshell' "$LIVE/hyprland.lua" 2>/dev/null ||
    { echo "$(t "Canlı config Fanusshell değil; sync iptal." "The live config is not Fanusshell; sync cancelled.")" >&2; exit 1; }

# Giriş dosyasının require ettiği modüller (yeni eklenenler dahil) + conf'lar.
mapfile -t modules < <(grep -oP '^require\("\K[^"]+' "$LIVE/hyprland.lua" | grep -vx -e user -e colors)
files=(hyprland.lua hyprlock.conf hypridle.conf matugen/config.toml
    matugen/templates/colors.lua matugen/templates/colors.json
    matugen/templates/hyprlock-colors.conf)
for m in "${modules[@]}"; do files+=("${m//.//}.lua"); done

for f in "${files[@]}"; do
    [[ -f $LIVE/$f ]] || continue
    mkdir -p "$REPO/hypr/$(dirname -- "$f")"
    cp -- "$LIVE/$f" "$REPO/hypr/$f"
done
rsync -a --delete "$CONFIG_HOME/quickshell/fanusshell/" "$REPO/quickshell/fanusshell/"

git -C "$REPO" status --short
