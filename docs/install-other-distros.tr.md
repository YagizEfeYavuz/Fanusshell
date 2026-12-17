# Diğer dağıtımlara kurulum

[English](install-other-distros.md)

Ana [README](../README.tr.md) Arch tabanlı sistemler için yazıldı (CachyOS'ta denendi).
Bu sayfa diğer dağıtımlarda neyin kurulacağını sıralar. **Fedora ve Ubuntu'nun kendi sayfaları var
([Fedora](install-fedora.tr.md), [Ubuntu](install-ubuntu.tr.md)) ve denendi; diğerleri denenmedi.** Paket ve depo adları sık
değişir; güvenmeden önce her birini paket yöneticinle ara (`dnf search`, `apt search`, `zypper search`).

## Hangi dağıtım olursa olsun gerekenler

| Parça | Ne için | En az |
|-------|---------|-------|
| Hyprland | pencere yöneticisi | **0.55 ya da yeni** (Lua config); kurulum 0.57.2'de denendi |
| Quickshell | tüm arayüz | yeni bir sürüm |
| hyprlock, hypridle | kilit ekranı, boşta | Hyprland ile uyumlu |
| matugen | duvar kağıdından renk | yeni bir sürüm |
| awww | duvar kağıdı (eski adı `swww`) | |
| rsync, jq, git | kurucu ve betikler | |
| Yazı tipleri | simgeler ve yazı | Material Symbols (variable, Rounded), Rubik |
| Qt resim biçimleri | hareketli maskot/duvar kağıdı | `qt6-imageformats` (webp, gif) |
| grim, slurp, wl-clipboard, cliphist, wf-recorder | ekran görüntüsü, pano, kayıt | |
| brightnessctl, playerctl, wireplumber, libnotify | parlaklık, medya, ses, `notify-send` | |
| hyprsunset | gece ışığı | |
| NetworkManager, bluez, upower, power-profiles-daemon | Wi-Fi, Bluetooth, pil, güç | |
| polkit ajanı, gnome-keyring, sddm | yetki penceresi, parolalar, giriş ekranı | |
| starship | kabuk prompt'u (**zorunlu**) | yeni bir sürüm |

Zor kısım ilk dört satır: Hyprland 0.55+ ve Quickshell yeni; birçok dağıtımda eski sürüm var ya da hiç yok.
Dağıtımındaki Hyprland 0.55'ten eskiyse Lua config yüklenmez.

Arch, Fedora ve Ubuntu/Debian'da `scripts/install.sh` eksik programları (ve zorunlu starship prompt'unu) kendisi
kurar. Diğer dağıtımlarda yalnızca denetler ve neyin eksik olduğunu söyler: paket yöneticinle kur ve kurucuyu
`--no-deps` ile başlat. starship her yerde zorunlu: https://starship.rs/guide/#%F0%9F%9A%80-installation

## Fedora

Kendi sayfası var; her şeyi kuran bir kurucuyla: [install-fedora.tr.md](install-fedora.tr.md).

## Ubuntu ve Debian

Kendi sayfası var; her şeyi kuran bir kurucuyla (Hyprland 0.55+ ulaşılabilir olmalı):
[install-ubuntu.tr.md](install-ubuntu.tr.md).

## openSUSE Tumbleweed

Tumbleweed yeni sürümleri izler. `hyprland`, `hyprlock`, `hypridle` ve `quickshell`'i `zypper search` ile ara;
biri yoksa kaynaktan derle. Diğer araçların adları Fedora'dakiyle aynı, yalnızca `libnotify-tools`.

## NixOS

`programs.hyprland.enable = true;` yap, `quickshell`, `hyprlock`, `hypridle`, `hyprsunset`, `matugen`,
`awww`, `grim`, `slurp`, `wl-clipboard`, `cliphist`, `wf-recorder`, `brightnessctl`, `playerctl`,
`libnotify`, `rsync` ve `jq`'yu `environment.systemPackages`'a ekle. Kanalında Hyprland 0.55 ya da yeni
olduğundan emin ol. `scripts/install.sh` dosyaları `~/.config` içine kopyalar, Home Manager bunları
ezebilir; config'i tek yerden yönet.

## Kurulumdan sonra

README'deki gibi `scripts/install.sh` çalıştır. Dağıtımında bir şey çalışmazsa dağıtımı, Hyprland sürümünü
(`hyprctl version`) ve tam hata mesajını yazarak bir issue aç.
