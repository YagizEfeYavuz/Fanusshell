# Ubuntu'ya (ve Debian tabanlılara) kurulum

[English](install-ubuntu.md) · [Diğer tüm dağıtımlar](install-other-distros.tr.md)

Ubuntu'da da paket işini kurucu yapar; tek katı koşul: **Hyprland 0.55 ya da yenisi ulaşılabilir olmalı**.
Ubuntu'nun kendi depolarında bu yalnızca yeni sürümlerde var (Hyprland wiki'si Ubuntu 26.04 LTS'i,
`universe` deposu üzerinden listeler). Eski bir Ubuntu'da kurucu hiçbir şey kurmadan durur ve bulduğu sürümü söyler.

```bash
sudo apt install git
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
| `universe` deposu | `add-apt-repository` ile açılır |
| Hyprland, hyprlock, hypridle, hyprsunset | `apt`; sunulan Hyprland 0.55'ten eskiyse durur |
| Quickshell | sürümünde varsa `apt`, yoksa kaynaktan derlenir (bunun için git, cmake, ninja ve Qt 6 geliştirme paketleri kurulur; `~/.local`'a gider) |
| rsync, jq, git, curl, kitty, firefox, nautilus, grim, slurp, wl-clipboard, cliphist, wf-recorder, brightnessctl, playerctl, wireplumber, libnotify-bin, network-manager, bluez, upower, power-profiles-daemon, policykit-1-gnome, gnome-keyring, sddm, Qt resim biçimleri ve QML modülleri | `apt` (sürümünde olmayan paket uyarıyla atlanır) |
| matugen | `cargo install` (kurucu önce `cargo`'yu kurar) |
| awww (ya da eski adı swww) | paketliyse `apt`; değilse `cargo` ile kaynaktan derlenir (önce codeberg.org/LGFae/awww, olmazsa github.com/LGFae/swww). İkisi de çalışır |
| Material Symbols Rounded, Rubik | `~/.local/share/fonts/fanusshell/` içine indirilir |
| **starship** (zorunlu) | resmi sürüm indirilir, SHA-256 toplamı doğrulanır, `~/.local/bin` içine konur |

Kurucunun yalnızca denetleyip hiçbir şey kurmamasını istersen `--no-deps` ile çalıştır.

## Ubuntu'n çok eskiyse

Daha yeni bir Ubuntu sürümü kullan ya da güncel Hyprland taşıyan bir PPA ekleyip kurucuya söyle:

```bash
FANUSSHELL_UBUNTU_PPA=ppa:sahip/ad ~/Fanusshell/scripts/install.sh
```

Üçüncü taraf PPA'yı Ubuntu denetlemez; güvenmeden önce gerçekte hangi sürümü sunduğuna bak
(`apt policy hyprland`). Hyprland'in tamamını kaynaktan derlemek de mümkün (Hyprland wiki'sine bak), ama
kurucu bunu senin yerine yapmaz.

## starship

starship zorunludur. Kurucu kurulumdan sonra `~/.bashrc` dosyasına (kullanıyorsan `~/.zshrc` ve fish'in
`config.fish` dosyasına da) prompt'u başlatan küçük, işaretli bir blok ekler; `~/.config/starship.toml` yoksa
yazar (var olana dokunulmaz). Görmek için yeni bir terminal aç. Geri almak için: `fanusshell starship unwire`.
Nerede bağlı olduğunu görmek için: `fanusshell starship status`.

Sonrası [README](../README.tr.md)'deki gibi: Hyprland'e çıkış yapıp yeniden gir ve sistem servislerini
`sudo systemctl enable --now NetworkManager bluetooth` ile aç.
