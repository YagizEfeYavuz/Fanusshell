# Diğer dağıtımlara kurulum

[English](install-other-distros.md)

Ana [README](../README.tr.md) Arch tabanlı sistemler için yazıldı (CachyOS'ta denendi).
Bu sayfa diğer dağıtımlarda neyin kurulacağını sıralar. **Fedora ve Ubuntu denendi, diğerleri denenmedi.** Paket ve depo adları sık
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

Zor kısım ilk dört satır: Hyprland 0.55+ ve Quickshell yeni; birçok dağıtımda eski sürüm var ya da hiç yok.
Dağıtımındaki Hyprland 0.55'ten eskiyse Lua config yüklenmez.

Betikler ve kurucu dağıtımdan bağımsız çalışır, ama "kurulu değil" uyarıları `sudo pacman -S ...` yazar;
bunu "bu paketi kendi paket yöneticinle kur" diye oku.

## Fedora

Hyprland ve Quickshell, gönüllülerin bakımını yaptığı COPR depolarından gelir.

```bash
sudo dnf install dnf-plugins-core
sudo dnf copr enable solopasha/hyprland
sudo dnf copr enable errornointernet/quickshell
sudo dnf install hyprland hyprlock hypridle hyprsunset quickshell
```

Sonra Fedora'nın kendi paketleri:

```bash
sudo dnf install rsync jq git kitty firefox nautilus grim slurp wl-clipboard brightnessctl playerctl wireplumber libnotify NetworkManager bluez upower power-profiles-daemon polkit gnome-keyring sddm qt6-qtimageformats
```

`cliphist`, `wf-recorder`, `matugen` ve `awww` pakette olmayabilir. Kendi sitelerinden indir ya da
`cargo install` ile kur (önce `sudo dnf install cargo`). İki yazı tipi Google Fonts'ta: `.ttf`
dosyalarını `~/.local/share/fonts/` içine koy ve `fc-cache -f` çalıştır.

Son olarak `sudo systemctl enable --now NetworkManager bluetooth` ve README'deki Fanusshell adımları
(klonla, sonra `scripts/install.sh`).

## Ubuntu ve Debian

İlk deneme için önerilmez. Ubuntu LTS ve Debian stable'da Hyprland 0.55+ ve Quickshell yok; bunları
derlemek için o sürümlerde bulunmayan yeni derleyici ve Wayland kitaplıkları gerekir. Kabaca:

1. Temel paketleri kur: `sudo apt install git rsync jq grim slurp wl-clipboard brightnessctl playerctl wireplumber libnotify-bin network-manager bluez upower power-profiles-daemon policykit-1-gnome gnome-keyring sddm kitty firefox nautilus`.
2. Hyprland, hyprlock, hypridle ve hyprsunset'i kendi depolarından derle; Hyprland wiki'sindeki derleme
   adımlarını izle. Derleme bağımlılıkları için yeni bir Ubuntu (ya da Debian testing) gerekir.
3. Quickshell'i kaynaktan derle (Qt 6 geliştirme paketleri, `cmake`, `ninja-build` gerekir).
4. `matugen` ve `awww`'yu `cargo install` ile, `cliphist` ve `wf-recorder`'ı kaynaktan ya da sürümlerden kur.
5. İki yazı tipini `~/.local/share/fonts/` içine ekle.

Bu çok geliyorsa bu kurulum için Arch tabanlı bir dağıtım (ya da yukarıdaki COPR depolarıyla Fedora) daha uygun.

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
