#!/usr/bin/env bash
# Repo -> ~/.config. Sıra: doğrula, yedekle, kopyala, etkinleştir.
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

# --yes: soru sormadan kur, --no-deps: bağımlılık kurulumunu atla (yalnızca kontrol).
YES=() DEPS=1
for arg in "$@"; do
    case $arg in
        --yes | -y) YES=(--yes) ;;
        --no-deps) DEPS=0 ;;
        *) echo "usage: install.sh [--yes] [--no-deps]" >&2; exit 2 ;;
    esac
done

REPO="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/fanusshell"
# matugen'in (veya wallpaper.sh'ın) yazdığı dosyalar: yalnızca yoksa kopyalanır.
GENERATED=(colors.lua hyprlock-colors.conf hyprlock-wallpaper.conf hyprlock-lang.conf)

# Klavye düzeni ilk kurulumda bir kez seçilir: eldeki input.lua'da yazan,
# yoksa sistemin düzeni; terminalden çalışıyorsa sorulur.
choose_keyboard() {
    local input="$CONFIG_HOME/hypr/input.lua" layouts='^[[:lower:]]+(,[[:lower:]]+)*$' answer
    KB_LAYOUT="" KB_VARIANT=""
    [[ -e $CONFIG_HOME/hypr/keyboard.lua ]] && return 0
    if [[ -f $input ]]; then
        KB_LAYOUT="$(sed -nE 's/^[[:space:]]*kb_layout[[:space:]]*=[[:space:]]*"([^"]*)".*/\1/p' "$input" | head -n1)"
        KB_VARIANT="$(sed -nE 's/^[[:space:]]*kb_variant[[:space:]]*=[[:space:]]*"([^"]*)".*/\1/p' "$input" | head -n1)"
    fi
    if [[ -z $KB_LAYOUT ]] && command -v localectl >/dev/null; then
        local system
        system="$(localectl status 2>/dev/null || true)"
        KB_LAYOUT="$(sed -nE 's/^[[:space:]]*X11 Layout:[[:space:]]*//p' <<<"$system")"
        KB_VARIANT="$(sed -nE 's/^[[:space:]]*X11 Variant:[[:space:]]*//p' <<<"$system")"
    fi
    # Değerler Lua koduna yazılır: yalnızca güvenli karakterler.
    [[ $KB_LAYOUT =~ $layouts ]] || KB_LAYOUT=tr KB_VARIANT=""
    [[ $KB_VARIANT =~ ^[[:lower:][:digit:]_,-]*$ ]] || KB_VARIANT=""
    [[ -t 0 ]] || return 0
    while true; do
        read -r -p "$(t "Klavye düzeni" "Keyboard layout") [$KB_LAYOUT]: " answer || return 0
        [[ -n $answer && $answer != "$KB_LAYOUT" ]] || return 0
        [[ $answer =~ $layouts ]] && break
        echo "$(t "Örnek: tr, us, de ya da tr,us" "Examples: tr, us, de or tr,us")"
    done
    KB_LAYOUT="$answer" KB_VARIANT=""
}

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
    [[ -e $dest/keyboard.lua ]] ||
        printf -- '-- Klavye düzeni (hyprland kb_layout / kb_variant).\nreturn { layout = "%s", variant = "%s" }\n' \
            "$KB_LAYOUT" "$KB_VARIANT" >"$dest/keyboard.lua"
    [[ -e $dest/user.lua ]] || cp -- "$REPO/hypr/user.lua.example" "$dest/user.lua"
    # Giriş dosyası en son: Hyprland yeniden yüklediğinde modüller yerinde olsun.
    cp -- "$REPO/hypr/hyprland.lua" "$dest/hyprland.lua"
}

# Kurulumun kendisi için gerekenler: eksikse soru sormadan ve dosyalara
# dokunmadan, hepsini birden söyleyerek dur. (program:paket)
need_tools() {
    local tool missing=() pkgs=()
    for tool in rsync:rsync Hyprland:hyprland starship:starship; do
        command -v "${tool%%:*}" >/dev/null || { missing+=("${tool%%:*}"); pkgs+=("${tool#*:}"); }
    done
    ((${#missing[@]})) || return 0
    echo "$(t "Kurulum için gerekli programlar eksik:" "Programs the installer needs are missing:") ${missing[*]}" >&2
    echo "    $("$REPO/scripts/deps.sh" hint "${pkgs[@]}")" >&2
    echo "$(t "Ya da --no-deps olmadan çalıştır: gerekenleri kendisi kurar." "Or run without --no-deps: it installs what is needed.")" >&2
    echo "$(t "Hiçbir şey değiştirilmedi." "Nothing was changed.")" >&2
    exit 1
}

# ~/.local/bin (starship, matugen, awww buraya kurulur) bu betikte de görünsün.
export PATH="$HOME/.local/bin:$PATH"
if ((DEPS)); then
    if ((${#YES[@]})) || [[ -t 0 ]]; then
        "$REPO/scripts/deps.sh" "${YES[@]}"
    else
        # Terminal yok (örn. Güncelle düğmesi): soru sorulamaz ve sudo istenemez.
        # Yalnızca sudo'suz kurulabilen starship tamamlanır; gerisi elle: install.sh'ı terminalde çalıştır.
        "$REPO/scripts/deps.sh" --user-only
    fi
fi
need_tools
choose_keyboard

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
echo "$(t "==> Yedekleniyor" "==> Backing up")"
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
mkdir -p "$DATA_HOME/fanusshell/wallpapers"
rsync -a --include='*.jpg' --include='*.png' --exclude='*' "$REPO/wallpapers/" "$DATA_HOME/fanusshell/wallpapers/"
ln -sfn -- "$REPO/scripts/fanusshell" "$HOME/.local/bin/fanusshell"
deploy_hypr "$CONFIG_HOME/hypr"
"$REPO/scripts/lang.sh" sync
"$REPO/scripts/starship.sh" wire

if [[ -e $CONFIG_HOME/quickshell/shell.qml ]]; then
    echo "$(t "Uyarı: ~/.config/quickshell/shell.qml var; bu durumda 'qs -c fanusshell' bulunamaz." "Warning: ~/.config/quickshell/shell.qml exists, so 'qs -c fanusshell' will not be found.")" >&2
fi

# 4. Açık bir Hyprland oturumu varsa uygula.
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    echo "$(t "==> Hyprland yeniden yükleniyor" "==> Reloading Hyprland")"
    hyprctl reload >/dev/null
    # Çalışan kabuk dosyalar kopyalanırken yarım hali yüklemiş olabilir
    # ("X is not a type"); her şey yerindeyken bir kez daha yüklesin.
    touch "$CONFIG_HOME/quickshell/fanusshell/shell.qml"
    qs -c fanusshell -n -d >/dev/null 2>&1 || true
fi

missing=()
for pkg in matugen awww hypridle; do
    command -v "$pkg" >/dev/null && continue
    [[ $pkg == awww ]] && command -v swww >/dev/null && continue # swww = awww'nin eski adı
    missing+=("$pkg")
done
if ((${#missing[@]})); then
    echo
    echo "$(t "Eksik paketler (tema/duvar kağıdı/otomatik kilit için):" "Missing packages (for theming, wallpaper and auto lock):")"
    echo "    sudo pacman -S --needed ${missing[*]}"
    echo "    fanusshell wallpaper restore"
fi
echo "$(t "Bitti. Geri dönmek için: fanusshell restore original" "Done. To go back: fanusshell restore original")"
