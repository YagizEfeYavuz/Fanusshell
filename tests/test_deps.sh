# Tek komutla bütün paketler: yardımcı yoksa önce yay, sonra paketler, sonra hizmetler.
. "$(dirname -- "$0")/lib.sh"

# Gerçek yay/paru görünmesin: PATH'te yalnızca sahteler ve gereken temel araçlar.
mkdir -p "$T/tools"
for tool in bash env dirname readlink cat mktemp rm chmod grep; do ln -s "$(command -v "$tool")" "$T/tools/$tool"; done
run() { PATH="$T/bin:$T/tools" "$REPO/scripts/deps.sh" </dev/null >/dev/null 2>&1; }
order() { grep -nE -- "$1" "$LOG" | head -1 | cut -d: -f1; }

fake pacman 'exit 1'          # tlp vb. kurulu değil
fake systemctl '[[ $1 != is-active ]]' # başka ağ yöneticisi yok
fake git 'mkdir -p "${@: -1}"'
# makepkg yay'ı "kurar".
fake makepkg 'printf "#!/usr/bin/env bash\necho \"yay \$*\" >>\"\$LOG\"\n" >"'"$T"'/bin/yay"; chmod +x "'"$T"'/bin/yay"'
ln -s "$(command -v mkdir)" "$T/tools/mkdir"

run || fail "yardımcı yokken betik başarısız"
logged '^sudo pacman -S --needed base-devel git'
logged '^git clone https://aur.archlinux.org/yay-bin.git'
logged '^makepkg -si'
logged '^yay -S --needed .*hyprland .*ttf-rubik-vf'
for p in jq qt6-imageformats cliphist hyprsunset wf-recorder sddm power-profiles-daemon; do
    logged "^yay -S --needed .* $p( |\$)"
done
not_logged 'wallpaperengine'
(($(order '^makepkg') < $(order '^yay -S'))) || fail "önce yay kurulmalı"
logged '^sudo systemctl enable --now NetworkManager'
logged '^sudo systemctl enable --now bluetooth'

# Yardımcı varsa yeniden kurulmaz.
: >"$LOG"
fake yay
fake pacman '[[ $2 == tlp ]]'          # tlp kurulu: power-profiles-daemon onunla çakışır
fake systemctl '[[ $1 == is-active ]] && exit 0; exit 0' # başka ağ yöneticisi çalışıyor
run || fail "yardımcı varken betik başarısız"
not_logged '^(makepkg|git clone)'
not_logged 'power-profiles-daemon'
not_logged 'enable --now NetworkManager'
logged '^sudo systemctl enable --now bluetooth'
finish
