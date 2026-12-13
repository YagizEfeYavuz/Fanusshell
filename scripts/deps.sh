#!/usr/bin/env bash
# Fanusshell'in bütün paketleri tek seferde: gerekirse önce AUR yardımcısı (yay),
# sonra paketler, sonra hizmetler. install.sh'tan önce bir kez çalıştırılır.
set -euo pipefail
. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

if ((EUID == 0)); then
    echo "$(t "sudo ile çağırma; gerekince betik kendisi ister" "do not run with sudo; the script asks when it needs it")" >&2
    exit 1
fi

PACKAGES=(
    # arayüz
    hyprland quickshell hyprlock hypridle matugen awww rsync git jq
    ttf-material-symbols-variable ttf-rubik-vf qt6-imageformats
    # kısayolların açtığı uygulamalar ve araçlar
    kitty firefox nautilus code grim slurp wl-clipboard cliphist
    brightnessctl playerctl wireplumber libnotify hyprsunset wf-recorder
    # ayarlar sayfaları, oturum ve giriş ekranı
    networkmanager bluez upower polkit-gnome gnome-keyring sddm
)
# tlp ya da tuned-ppd kuruluysa power-profiles-daemon onlarla çakışır.
if ! pacman -Qq tlp >/dev/null 2>&1 && ! pacman -Qq tuned-ppd >/dev/null 2>&1; then
    PACKAGES+=(power-profiles-daemon)
fi

# 1. AUR yardımcısı.
helper="$(command -v yay || command -v paru || true)"
if [[ -z $helper ]]; then
    echo "$(t "==> AUR yardımcısı (yay) kuruluyor" "==> Installing the AUR helper (yay)")"
    sudo pacman -S --needed base-devel git
    build="$(mktemp -d)"
    trap 'rm -rf -- "$build"' EXIT
    git clone https://aur.archlinux.org/yay-bin.git "$build/yay-bin"
    (cd -- "$build/yay-bin" && makepkg -si)
    helper=yay
fi

# 2. Paketler.
echo "$(t "==> Paketler kuruluyor" "==> Installing packages")"
"$helper" -S --needed "${PACKAGES[@]}"

# 3. Hizmetler. Ağı başka bir program yönetiyorsa NetworkManager açılmaz.
if ! systemctl is-active --quiet systemd-networkd iwd dhcpcd connman; then
    sudo systemctl enable --now NetworkManager
fi
sudo systemctl enable --now bluetooth
