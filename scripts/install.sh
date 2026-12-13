#!/usr/bin/env bash
# Repo -> ~/.config. Sıra: doğrula, yedekle, kopyala, etkinleştir.
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

REPO="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fanusshell"
# matugen'in (veya wallpaper.sh'ın) yazdığı dosyalar: yalnızca yoksa kopyalanır.
GENERATED=(colors.lua hyprlock-colors.conf hyprlock-wallpaper.conf hyprlock-lang.conf)

# Repo dosyalarını bir hypr klasörüne yerleştirir. Fanusshell'e ait olmayan
# dosyalara dokunulmaz; üretilen dosyalar yalnızca yoksa kopyalanır.
deploy_hypr() { # $1 = hedef klasör
    local dest="$1" g excludes=(--exclude=/hyprland.lua --exclude=/colors.json)
    mkdir -p "$dest"
    for g in "${GENERATED[@]}"; do
        excludes+=(--exclude="/$g") # baştaki "/" matugen/templates'i etkilemez
        [[ -e $dest/$g ]] || cp -- "$REPO/hypr/$g" "$dest/$g"
    done
    rsync -a "${excludes[@]}" "$REPO/hypr/" "$dest/"
    [[ -e $dest/user.lua ]] || cp -- "$REPO/hypr/user.lua.example" "$dest/user.lua"
    # Giriş dosyası en son: Hyprland yeniden yüklediğinde modüller yerinde olsun.
    cp -- "$REPO/hypr/hyprland.lua" "$dest/hyprland.lua"
}

# 1. Bozuk bir config canlıya hiç ulaşmasın: sonucu önce geçici klasörde
# kur (user.lua ve onun require ettikleri dahil) ve orada doğrula.
echo "$(t "==> Lua config doğrulanıyor" "==> Checking the Lua config")"
staging="$(mktemp -d)"
trap 'rm -rf -- "$staging"' EXIT
[[ -d $CONFIG_HOME/hypr ]] && cp -a -- "$CONFIG_HOME/hypr/." "$staging/"
deploy_hypr "$staging"
if ! out="$(Hyprland --verify-config -c "$staging/hyprland.lua" 2>&1)"; then
    sed -n '/parsing result/,$p' <<<"$out" >&2
    echo "$(t "Doğrulama başarısız; hiçbir şey değiştirilmedi." "Check failed; nothing was changed.")" >&2
    exit 1
fi

# 2. Yedek (+ Fanusshell öncesi halin döndürmeye girmeyen tek seferlik kopyası).
echo "==> Yedekleniyor"
"$REPO/scripts/backup.sh"
if [[ ! -e $DATA_HOME/fanusshell-original ]]; then
    latest="$("$REPO/scripts/backup.sh" --list | tail -n1)"
    [[ -n $latest ]] && cp -a -- "$DATA_HOME/fanusshell-backups/$latest" "$DATA_HOME/fanusshell-original"
fi

# 3. Kopyala.
echo "$(t "==> Dosyalar kopyalanıyor" "==> Copying files")"
mkdir -p "$CONFIG_HOME/quickshell/fanusshell" "$STATE" "$HOME/.local/bin"
rsync -a --delete --delay-updates "$REPO/quickshell/fanusshell/" "$CONFIG_HOME/quickshell/fanusshell/"
[[ -e $STATE/colors.json ]] || cp -- "$REPO/hypr/colors.json" "$STATE/colors.json"
ln -sfn -- "$REPO/scripts/fanusshell" "$HOME/.local/bin/fanusshell"
deploy_hypr "$CONFIG_HOME/hypr"
"$REPO/scripts/lang.sh" sync

if [[ -e $CONFIG_HOME/quickshell/shell.qml ]]; then
    echo "Uyarı: ~/.config/quickshell/shell.qml var; bu durumda 'qs -c fanusshell' bulunamaz." >&2
fi

# 4. Açık bir Hyprland oturumu varsa uygula.
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    echo "$(t "==> Hyprland yeniden yükleniyor" "==> Reloading Hyprland")"
    hyprctl reload >/dev/null
    qs -c fanusshell -n -d >/dev/null 2>&1 || true
fi

missing=()
for pkg in matugen awww hypridle; do
    command -v "$pkg" >/dev/null || missing+=("$pkg")
done
if ((${#missing[@]})); then
    echo
    echo "$(t "Eksik paketler (tema/duvar kağıdı/otomatik kilit için):" "Missing packages (for theming, wallpaper and auto lock):")"
    echo "    sudo pacman -S --needed ${missing[*]}"
    echo "    fanusshell wallpaper restore"
fi
echo "$(t "Bitti. Geri dönmek için: fanusshell restore original" "Done. To go back: fanusshell restore original")"
