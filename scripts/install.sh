#!/usr/bin/env bash
# Repo -> ~/.config. Sıra: doğrula, yedekle, kopyala, etkinleştir.
set -euo pipefail

REPO="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fishy"
# matugen'in (veya wallpaper.sh'ın) yazdığı dosyalar: yalnızca yoksa kopyalanır.
GENERATED=(colors.lua hyprlock-colors.conf hyprlock-wallpaper.conf)

# 1. Bozuk bir config canlıya hiç ulaşmasın.
echo "==> Lua config doğrulanıyor"
if ! out="$(Hyprland --verify-config -c "$REPO/hypr/hyprland.lua" 2>&1)"; then
    sed -n '/parsing result/,$p' <<<"$out" >&2
    echo "Doğrulama başarısız; hiçbir şey değiştirilmedi." >&2
    exit 1
fi

# 2. Yedek (+ Fishy öncesi halin döndürmeye girmeyen tek seferlik kopyası).
echo "==> Yedekleniyor"
"$REPO/scripts/backup.sh"
if [[ ! -e $DATA_HOME/fishy-original ]]; then
    latest="$("$REPO/scripts/backup.sh" --list | tail -n1)"
    [[ -n $latest ]] && cp -a -- "$DATA_HOME/fishy-backups/$latest" "$DATA_HOME/fishy-original"
fi

# 3. Kopyala. Mevcut, Fishy'ye ait olmayan dosyalara dokunulmaz.
echo "==> Dosyalar kopyalanıyor"
mkdir -p "$CONFIG_HOME/hypr" "$CONFIG_HOME/quickshell/fishy" "$STATE" "$HOME/.local/bin"
excludes=(--exclude=/hyprland.lua --exclude=/colors.json)
for g in "${GENERATED[@]}"; do
    excludes+=(--exclude="/$g")
    [[ -e $CONFIG_HOME/hypr/$g ]] || cp -- "$REPO/hypr/$g" "$CONFIG_HOME/hypr/$g"
done
# Baştaki "/" yalnızca kökü dışlar; matugen/templates aynen kopyalanır.
rsync -a "${excludes[@]}" "$REPO/hypr/" "$CONFIG_HOME/hypr/"
rsync -a --delete "$REPO/quickshell/fishy/" "$CONFIG_HOME/quickshell/fishy/"
[[ -e $STATE/colors.json ]] || cp -- "$REPO/hypr/colors.json" "$STATE/colors.json"
[[ -e $CONFIG_HOME/hypr/user.lua ]] || cp -- "$REPO/hypr/user.lua.example" "$CONFIG_HOME/hypr/user.lua"
ln -sfn -- "$REPO/scripts/fishy" "$HOME/.local/bin/fishy"
# Giriş dosyası en son: Hyprland yeniden yüklediğinde modüller yerinde olsun.
cp -- "$REPO/hypr/hyprland.lua" "$CONFIG_HOME/hypr/hyprland.lua"

if [[ -e $CONFIG_HOME/quickshell/shell.qml ]]; then
    echo "Uyarı: ~/.config/quickshell/shell.qml var; bu durumda 'qs -c fishy' bulunamaz." >&2
fi

# 4. Açık bir Hyprland oturumu varsa uygula.
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    echo "==> Hyprland yeniden yükleniyor"
    hyprctl reload >/dev/null
    qs -c fishy -n -d >/dev/null 2>&1 || true
fi

missing=()
for pkg in matugen awww hypridle; do
    command -v "$pkg" >/dev/null || missing+=("$pkg")
done
if ((${#missing[@]})); then
    echo
    echo "Eksik paketler (tema/duvar kağıdı/otomatik kilit için):"
    echo "    sudo pacman -S --needed ${missing[*]}"
    echo "    fishy wallpaper restore"
fi
echo "Bitti. Geri dönmek için: fishy restore original"
