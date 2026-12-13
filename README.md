# Fishy

CachyOS + Hyprland için Lua ile yazılmış, üst barsız, Material You temalı config.
Arayüz katmanı Quickshell (buzlu cam, Material You); wofi / rofi yok.

## Gereksinimler

- Hyprland >= 0.55 (Lua config). 0.57.2 ile doğrulandı.
- `quickshell`, `ttf-material-symbols-variable`, `hyprlock`, `rsync`
- `matugen`, `awww` (swww'nin yeni adı), `hypridle`
- Kısayollarda geçenler: `kitty firefox nautilus code grim slurp wl-clipboard brightnessctl playerctl wireplumber libnotify`

```bash
sudo pacman -S --needed hyprland quickshell hyprlock hypridle matugen awww rsync ttf-material-symbols-variable
```

## Kurulum

```bash
git clone https://github.com/YagizEfeYavuz/Fishy.git ~/Fishy
```

```bash
~/Fishy/scripts/install.sh
```

Repo'yu kurulumdan sonra taşırsan `install.sh`'ı yeni yerinden tekrar çalıştır
(`~/.local/bin/fishy` repo'ya bağlıdır).

## Yapı ve bağlantılar

```
hypr/hyprland.lua ─ require ─> env, monitors, input, keybinds,
                               appearance (─> colors.lua), animations,
                               rules, autostart, user (varsa)
autostart.lua ─> qs -c fishy ─> quickshell/fishy/shell.qml ─> modules/*
keybinds.lua  ─> qs ipc -c fishy call <launcher|corner|powermenu|settings> toggle ─> IpcHandler
wallpaper.sh  ─> awww (resim) + matugen (renk) ─┬─> colors.lua           (Hyprland)
                                                ├─> colors.json          (Theme.qml)
                                                └─> hyprlock-colors.conf (hyprlock)
```

| Dosya | Görevi |
|---|---|
| `hypr/env.lua` | Ortam değişkenleri |
| `hypr/monitors.lua` | Ekran kuralları |
| `hypr/input.lua` | Klavye (tr), touchpad, hareketler |
| `hypr/keybinds.lua` | Kısayollar ve uygulama adları |
| `hypr/appearance.lua` | Boşluk, köşe, gölge, blur, renk |
| `hypr/animations.lua` | Yay ve bezier eğrileri |
| `hypr/rules.lua` | Pencere ve katman kuralları |
| `hypr/autostart.lua` | `hl.on("hyprland.start")` — `exec-once` karşılığı |
| `hypr/hyprlock.conf`, `hypridle.conf` | Kilit ve boşta kalma (hyprlang) |
| `hypr/matugen/` | Renk şablonları |
| `sddm/fishy/` | Giriş ekranı teması (`scripts/sddm.sh` kurar) |
| `quickshell/fishy/theme/Theme.qml` | Renk paleti (canlı güncellenir) |
| `quickshell/fishy/modules/launcher/` | Uygulama başlatıcı |
| `quickshell/fishy/modules/quick/` | Hızlı ayarlar, medya, bildirim listesi |
| `quickshell/fishy/modules/notifications/` | Bildirim balonları (`services/Notifs.qml` sunucu) |
| `quickshell/fishy/lock.qml`, `modules/lock/` | Animasyonlu kilit ekranı (`scripts/lock.sh`) |
| `quickshell/fishy/modules/clipboard/` | Pano geçmişi |
| `quickshell/fishy/modules/osd/` | Ses / parlaklık göstergesi |
| `quickshell/fishy/modules/dock/` | Alt dock (sabit uygulamalar `Dock.qml` içinde) |
| `quickshell/fishy/modules/desktop/` | Masaüstü widget'ları |
| `quickshell/fishy/modules/settings/` | Ayarlar penceresi |
| `quickshell/fishy/modules/powermenu/` | Kapatma menüsü |

`~/.config/quickshell/shell.qml` oluşturma: Quickshell o zaman alt klasörleri
(`fishy` dahil) yok sayar.

## Lua config notları

- Hyprland `hyprland.lua` dosyasını doğrudan çalıştırır; üretici/köprü yoktur.
- `exec-once` yerine `hl.on("hyprland.start", ...)`.
- `hyprctl dispatch` de Lua ifadesi alır: `hyprctl dispatch 'hl.dsp.exit()'`.
- API listesi: `/usr/share/hypr/stubs/hl.meta.lua`
- Doğrulama: `Hyprland --verify-config -c hypr/hyprland.lua`

## Komutlar

| Komut | İş |
|---|---|
| `fishy install` | repo → `~/.config` (önce doğrular ve yedekler) |
| `fishy sync` | `~/.config` → repo |
| `fishy backup --list` | yedekleri listele |
| `fishy restore` | en son yedeğe dön |
| `fishy restore 2026-12-13_18-30-00` | belirli yedeğe dön |
| `fishy restore original` | Fishy öncesi hale dön |
| `fishy wallpaper <dosya\|random>` | duvar kağıdı + tema |
| `fishy menu` | güç menüsü |
| `fishy lock [test\|preview]` | animasyonlu kilit ekranı |
| `fishy sddm <preview\|install\|remove>` | giriş ekranı teması |

### Wallpaper Engine

`linux-wallpaperengine` kullanıyorsan `awww` yerine onu seç:

```bash
fishy wallpaper wpe <workshop-id>
```

Seçim hatırlanır ve her oturum açılışında geri gelir. Renkler sahnenin önizleme
resminden üretilir. `~/.config/hypr/scripts/wpe-auto-pause.py` varsa o da
başlatılır. Düz bir resim seçince Wallpaper Engine kapanır.

`fishy wallpaper random` resimleri `~/Pictures/Wallpapers` klasöründen seçer;
`Super+Shift+W` için oraya birkaç resim koy.

Yedekler `~/.local/share/fishy-backups/YYYY-MM-DD_HH-MM-SS/` altında; en yeni 5
tanesi tutulur. `~/.local/share/fishy-original/` döndürmeye girmez.

Hyprland açılmazsa TTY'den (Ctrl+Alt+F3): `~/Fishy/scripts/restore.sh original`

## Kısayollar

| Tuş | İş |
|---|---|
| `Ctrl+Alt+Del`, `Super+Esc` | Güç menüsü |
| `Super+L` / `Super+Shift+L` | Kilitle / uyku |
| `Super` (tek başına) | Terminal |
| `Super+Space` | Uygulama başlatıcı |
| `Super+A` | Hızlı ayarlar |
| `Super+V` | Pano geçmişi (`Shift+Delete` seçileni siler) |
| `Super+I` | Ayarlar penceresi |
| `Super+T` `W` `E` `C` | Terminal (kitty), tarayıcı, dosyalar, editör |
| `Super+M` / `Super+D` | Spotify / Discord gizli alanını aç-kapat (kapalıysa başlatır) |
| `Super+Q` `Super+F` `Super+Alt+Space` | Pencere kapat, tam ekran, yüzdür |
| `Super+1..0` | Çalışma alanı; `+Alt` taşı, `+Shift` sessiz taşı |
| `Super+Shift+W` | Rastgele duvar kağıdı |
| `Super+Shift+S` / `Print` | Alan / tam ekran görüntüsü |

Güç menüsünde: `← →` seç, `Enter` uygula, `Esc` kapat, harfler `K Y U O L`.
Kapat, yeniden başlat ve oturumu kapat ikinci kez onay ister.

## Kabuk

- **Hızlı ayarlar:** imleci sağ alt köşeye götür ya da `Super+A`. Wi-Fi,
  Bluetooth, uyanık tut, rahatsız etme, ses, parlaklık, medya ve bildirimler.
- **Dock:** imleci alt kenarın ortasına götür; boş çalışma alanında hep görünür.
- **Başlatıcı:** `Super+Space` ya da dock'taki ilk düğme. Yaz, `Enter`.
- **Widget'lar:** masaüstünde durur, pencerelerin altında kalır (aşağıya bak).
- **Pano:** `Super+V`. `cliphist` ve `wl-clipboard` gerekir.
- **Gösterge:** ses ya da parlaklık değişince sağ kenarda belirir.
- **Kilit ekranı:** animasyonlu kilit (aşağıda); yedeği `hypr/hyprlock.conf`.

Bildirimleri kabuk kendisi gösterir; yanında `mako`/`dunst` çalıştırma.

## Masaüstü widget'ları

`Super+I` → **Widget'lar**: dokunarak ekle ya da kaldır. Masaüstünde sürükleyerek taşınır,
üzerine gelince çıkan çarpıyla kaldırılır.

Büyük saat, kurabiye saat, tarih, takvim, hava durumu, müzik çalar, pil, sistem,
zaman çizgisi, zamanlayıcı, not, ses ve ışık, hızlı anahtarlar, uygulamalar, Fishy maskotu.

- Durum `~/.config/fishy/widgets.json` dosyasında saklanır.
- Hava durumu yalnızca widget açık ve şehir yazılıyken `wttr.in`'e sorulur (30 dakikada bir).
- `qs ipc -c fishy call widgets toggle <kimlik>`, `... widgets reset` ve `... widgets timer <dakika>` de kullanılabilir.

## Dock uygulamaları

`Super+I` → **Dock**: uygulama ara ve ekle, çıkar, oklarla sırala. Liste
`~/.config/fishy/dock.json` dosyasında saklanır (en çok 14 uygulama).
Dock'ta imlecin altındaki simgeler dalga halinde büyür, adı görünür; açılan uygulamanın
simgesi penceresi gelene kadar zıplar.

Bildirimi tıklayarak ya da yana çekerek silebilirsin.

## Görev görünümü ve kısayol rehberi

- `Super+Tab`: 10 çalışma alanı ve pencere önizlemeleri. Tıkla git, sürükleyip başka
  alana taşı, orta tık ya da çarpıyla kapat; oklar, `1`-`0`, `Enter`, `Esc` de çalışır.
  Bazı pencerelerin önizlemesi alınamaz, yerlerine simge görünür.
- `Super+F1`: kısayol rehberi.

## Renk modu ve stili

`Super+I` → **Görünüm** → **Renk stili**: koyu/açık ve dokuz matugen stili
(`fishy wallpaper theme light scheme-expressive`). Yalnızca Fishy'nin ve Hyprland'in
renklerini değiştirir.

## Giriş ekranı (SDDM)

```bash
fishy sddm preview   # pencerede dene
fishy sddm install   # kur ve etkinleştir (sudo)
fishy sddm remove    # kaldır, önceki tema geri gelir (sudo)
```

Kurulum o anki renkleri ve duvar kağıdını (Wallpaper Engine sahnesinden tek
kare) temaya gömer; duvar kağıdını değiştirince `install`'ı tekrar çalıştır.
Mevcut SDDM ayar dosyalarına dokunulmaz, yalnızca
`/etc/sddm.conf.d/zz-fishy.conf` eklenir. Gerekenler: `sddm`, `ttf-rubik-vf`.

## Animasyonlu kilit ekranı

```bash
fishy lock test      # kilitler; ne olursa olsun 30 sn sonra açılır
fishy lock preview   # kilitlemeden pencerede gösterir
fishy lock           # gerçek kilit
```

`Super+L`, güç menüsündeki **Kilitle**, boşta kalma ve uyku bu kilidi açar.
Ayrı bir Quickshell süreci olarak çalışır. Şu durumlarda kilidi hyprlock devralır
(`misc:allow_session_lock_restore`):

- süreç çökerse ya da PAM hata verirse,
- iki kez yanlış parola girilirse (sistem üç hatada hesabı 10 dakika kilitler),
- ekrandaki "Klasik kilit" yazısına tıklanırsa.

Boşta kalma ayarı `hypridle` açılışta okunduğu için kurulumdan sonra bir kez
oturumu kapatıp açmak gerekir.

## Güç menüsündeki maskot

Balık kapüşonlu Fishy maskotu bu repo için çizilmiş özgün bir karakterdir
(`quickshell/fishy/assets/mascot.py` üretir). Kendi resmini kullanmak için
`~/.config/fishy/power.webp` ya da `power.gif` koy.

## Ayarlar penceresi

`Super+I` veya hızlı ayarlar paneli. Sayfalar: Ağ, Bluetooth, Ses, Görünüm (Wallpaper
Engine sahneleri, pencere stili), Güç ve Ekran. Pencere stili seçimleri
`~/.config/hypr/look.lua` dosyasına yazılır; silersen varsayılanlara dönülür.

## Kapsam dışı

Üst bar yoktur.

## Lisans

[MIT](LICENSE)
