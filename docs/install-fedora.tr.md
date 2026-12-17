# Fedora'ya kurulum

[English](install-fedora.md) · [Diğer tüm dağıtımlar](install-other-distros.tr.md)

Fedora'da paket işini kurucu yapar. Sen yalnızca depoyu klonlayıp çalıştırırsın.

```bash
sudo dnf install git
```

```bash
git clone https://github.com/YagizEfeYavuz/Fanusshell.git ~/Fanusshell
```

```bash
~/Fanusshell/scripts/install.sh
```

Kurucu eksikleri listeler, bir kez sorar, sonra kurar (soruyu atlamak için `--yes` ekle).
Gerektiğinde `sudo` parolanı ister.

## Neyi kurar

| Ne | Nasıl |
|----|-------|
| Hyprland, hyprlock, hypridle, hyprsunset, Quickshell | `dnf`; `solopasha/hyprland` ve `errornointernet/quickshell` COPR depolarından |
| rsync, jq, git, kitty, firefox, nautilus, grim, slurp, wl-clipboard, wf-recorder, brightnessctl, playerctl, wireplumber, libnotify, NetworkManager, bluez, upower, power-profiles-daemon, polkit, gnome-keyring, sddm, Qt resim biçimleri | `dnf` |
| cliphist | `dnf`; `alternateved/cliphist` COPR deposundan |
| matugen | `cargo install` (kurucu önce `cargo`'yu kurar) |
| awww (ya da eski adı swww) | paketliyse `dnf`; değilse `cargo` ile kaynaktan derlenir (önce codeberg.org/LGFae/awww, olmazsa github.com/LGFae/swww). İkisi de çalışır |
| Material Symbols Rounded, Rubik | `~/.local/share/fonts/fanusshell/` içine indirilir |
| **starship** (zorunlu) | resmi sürüm indirilir, SHA-256 toplamı doğrulanır, `~/.local/bin` içine konur |

Yukarıdaki paketler dışında `~/.local` ve `~/.config` dışına dokunulmaz. Kurucunun hiçbir şey kurmamasını
istersen `--no-deps` ile çalıştır; o zaman yalnızca denetler ve neyin eksik olduğunu söyler.

## starship

starship zorunludur. Kurucu kurulumdan sonra `~/.bashrc` dosyasına (kullanıyorsan `~/.zshrc` ve fish'in
`config.fish` dosyasına da) prompt'u başlatan küçük, işaretli bir blok ekler; `~/.config/starship.toml` yoksa
yazar (var olana dokunulmaz). Görmek için yeni bir terminal aç. Geri almak için: `fanusshell starship unwire`.
Nerede bağlı olduğunu görmek için: `fanusshell starship status`.

## Bir depo eskimişse

COPR depolarına gönüllüler bakar ve yeni bir Fedora sürümünün gerisinde kalabilirler; örneğin Quickshell
derlemesi sistemindekinden eski bir Qt isteyebilir. Kurulum paket çakışmasıyla ya da 0.55'ten eski Hyprland
yüzünden durursa kurucuya başka bir COPR göster ve yeniden çalıştır:

```bash
FANUSSHELL_COPR_HYPRLAND=sahip/depo FANUSSHELL_COPR_QUICKSHELL=sahip/depo ~/Fanusshell/scripts/install.sh
```

Sonrası [README](../README.tr.md)'deki gibi: Hyprland'e çıkış yapıp yeniden gir ve sistem servislerini
`sudo systemctl enable --now NetworkManager bluetooth` ile aç.
