# Fanusshell

[English](README.md) · **Türkçe**

Arch tabanlı dağıtımlar için Lua ile yazılmış, üst barsız, Material You temalı Hyprland config'i.
Arayüz katmanı Quickshell (buzlu cam, Material You); wofi / rofi yok.

## Gereksinimler

- Arch Linux ya da Arch tabanlı bir dağıtım. CachyOS üzerinde denendi. Fedora ve Ubuntu'nun her şeyi kuran bir kurucuyla kendi sayfaları var: [Fedora](docs/install-fedora.tr.md), [Ubuntu](docs/install-ubuntu.tr.md). Diğer dağıtımlar için [docs/install-other-distros.tr.md](docs/install-other-distros.tr.md) (denenmedi).
- Hyprland >= 0.55 (Lua config). 0.57.2 ile doğrulandı.

## Kurulum

### 1. AUR aracı

`yay` ya da `paru` zaten kuruluysa geç.

```bash
sudo pacman -S --needed base-devel git
```

```bash
git clone https://aur.archlinux.org/yay-bin.git
```

```bash
makepkg -si -D yay-bin
```

### 2. Arayüz

```bash
yay -S --needed hyprland quickshell hyprlock hypridle matugen awww rsync jq ttf-material-symbols-variable ttf-rubik-vf qt6-imageformats
```

### 3. Uygulamalar

```bash
yay -S --needed kitty firefox nautilus code
```

### 4. Araçlar

```bash
yay -S --needed grim slurp wl-clipboard cliphist brightnessctl playerctl wireplumber libnotify hyprsunset wf-recorder starship
```

[starship](https://starship.rs) zorunlu: kurucu prompt'unu kabuğuna bağlar (aşağıya bak).

### 5. Sistem

`tlp` kullanıyorsan `power-profiles-daemon`'ı, ağı başka bir program yönetiyorsa `NetworkManager`'ı çıkar.

```bash
yay -S --needed networkmanager bluez upower power-profiles-daemon polkit-gnome gnome-keyring sddm
```

```bash
sudo systemctl enable --now NetworkManager bluetooth
```

### 6. Wallpaper Engine

Yalnızca Wallpaper Engine sahneleri için; kaynaktan derlenir, uzun sürer.

```bash
yay -S --needed linux-wallpaperengine-git
```

### 7. Fanusshell

```bash
git clone https://github.com/YagizEfeYavuz/Fanusshell.git ~/Fanusshell
```

```bash
~/Fanusshell/scripts/install.sh
```

Kurucu önce dağıtımın için eksik olanı kurar (Arch'ta `yay`/`paru`, Fedora'da `dnf`, Ubuntu'da `apt`; paketleri
listeler ve bir kez sorar; `--yes` soruyu atlar, `--no-deps` yalnızca denetler). Sonra hiçbir şeyi kopyalamadan
önce ayarları doğrular ve mevcut olanları yedekler.

**starship zorunludur ve otomatik kurulur:** kurucu `~/.bashrc` dosyasına (kullanıyorsan `~/.zshrc` ve fish'in
`config.fish` dosyasına da) küçük, işaretli bir blok ekler; `~/.config/starship.toml` yoksa yazar. Var olan
ayara dokunulmaz. `fanusshell starship unwire` bloğu kaldırır, `fanusshell starship status` nerede bağlı
olduğunu gösterir; `fanusshell restore original` da bloğu kaldırır.

Sonra:

1. Arka plan programları (boşta kilit, pano geçmişi, gece ışığı) başlasın diye bir kez
   **oturumu kapatıp Hyprland'e yeniden gir**.
2. İlk girişte hazır bir duvar kağıdı (`wallpapers/default.jpg`, `wallpapers/make_default.py` ile çizildi)
   kurulur ve renkler ondan üretilir. Kendi resmini kullanmak için Ayarlar > Görünüm'den seç ya da
   `~/.local/bin/fanusshell wallpaper <resim>` çalıştır; senin seçimin (ya da `~/.config/background.png`)
   hazır olanın önüne geçer.
3. Yalnızca `fanusshell` yazabilmek için `~/.local/bin` klasörü `PATH` içinde olmalı.
4. Tepsi simgesi olan uygulamalar (Discord, Steam gibi) hızlı ayarlarda (`Super+A`)
   **Arka planda** başlığı altında listelenir. Ek paket gerekmez. Simgeleri alacak
   başka bir tepsi ya da bar çalıştırma.

**Klavye düzeni:** ilk kurulum `input.lua`'nda yazan düzeni korur, yoksa sistemin düzenini
(`localectl`) alır; terminalden çalıştırınca onaylamanı ister. `~/.config/hypr/keyboard.lua`
dosyasında saklanır; sonraki kurulumlar ona dokunmaz.

**Güncelleme:**

```bash
git -C ~/Fanusshell pull
```

```bash
~/Fanusshell/scripts/install.sh
```

Çalışan kabuk kendini yeniden yükler. Sonrasında bir arka plan uygulaması hızlı
ayarlarda görünmüyorsa uygulamadan çıkıp yeniden başlat.

**Fanusshell'den önceki hale dönmek için:**

```bash
~/Fanusshell/scripts/restore.sh original
```

Repo'yu kurulumdan sonra taşırsan `install.sh`'ı yeni yerinden tekrar çalıştır
(`~/.local/bin/fanusshell` repo'ya bağlıdır).

## Yapı ve bağlantılar

```
hypr/hyprland.lua ─ require ─> env, monitors, input, keybinds,
                               appearance (─> colors.lua), animations,
                               rules, autostart, user (varsa)
autostart.lua ─> qs -c fanusshell ─> quickshell/fanusshell/shell.qml ─> modules/*
keybinds.lua  ─> qs ipc -c fanusshell call <launcher|corner|powermenu|settings> toggle ─> IpcHandler
wallpaper.sh  ─> awww (resim) + matugen (renk) ─┬─> colors.lua           (Hyprland)
                                                ├─> colors.json          (Theme.qml)
                                                └─> hyprlock-colors.conf (hyprlock)
```

| Dosya | Görevi |
|---|---|
| `hypr/env.lua` | Ortam değişkenleri |
| `hypr/monitors.lua` | Ekran kuralları |
| `hypr/input.lua` | Klavye, touchpad, hareketler |
| `hypr/keybinds.lua` | Kısayollar ve uygulama adları |
| `hypr/appearance.lua` | Boşluk, köşe, gölge, blur, renk |
| `hypr/animations.lua` | Yay ve bezier eğrileri |
| `hypr/rules.lua` | Pencere ve katman kuralları |
| `hypr/autostart.lua` | `hl.on("hyprland.start")` — `exec-once` karşılığı |
| `hypr/hyprlock.conf`, `hypridle.conf` | Kilit ve boşta kalma (hyprlang) |
| `hypr/matugen/` | Renk şablonları |
| `sddm/fanusshell/` | Giriş ekranı teması (`scripts/sddm.sh` kurar) |
| `quickshell/fanusshell/theme/Theme.qml` | Renk paleti (canlı güncellenir) |
| `quickshell/fanusshell/modules/launcher/` | Uygulama başlatıcı |
| `quickshell/fanusshell/modules/quick/` | Hızlı ayarlar, medya, bildirim listesi |
| `quickshell/fanusshell/modules/notifications/` | Bildirim balonları (`services/Notifs.qml` sunucu) |
| `quickshell/fanusshell/lock.qml`, `modules/lock/` | Animasyonlu kilit ekranı (`scripts/lock.sh`) |
| `quickshell/fanusshell/modules/clipboard/` | Pano geçmişi |
| `quickshell/fanusshell/modules/osd/` | Ses / parlaklık göstergesi |
| `quickshell/fanusshell/modules/dock/` | Alt dock (sabit uygulamalar `Dock.qml` içinde) |
| `quickshell/fanusshell/modules/desktop/` | Masaüstü widget'ları |
| `quickshell/fanusshell/modules/settings/` | Ayarlar penceresi |
| `quickshell/fanusshell/modules/powermenu/` | Kapatma menüsü |

`~/.config/quickshell/shell.qml` oluşturma: Quickshell o zaman alt klasörleri
(`fanusshell` dahil) yok sayar.

## Lua config notları

- Hyprland `hyprland.lua` dosyasını doğrudan çalıştırır; üretici/köprü yoktur.
- `exec-once` yerine `hl.on("hyprland.start", ...)`.
- `hyprctl dispatch` de Lua ifadesi alır: `hyprctl dispatch 'hl.dsp.exit()'`.
- API listesi: `/usr/share/hypr/stubs/hl.meta.lua`
- Doğrulama: `Hyprland --verify-config -c hypr/hyprland.lua`

## Komutlar

| Komut | İş |
|---|---|
| `fanusshell install` | repo → `~/.config` (önce doğrular ve yedekler) |
| `fanusshell update [check]` | GitHub'daki en son release'e güncelle (ya da yalnızca yeni sürüm var mı bak) |
| `fanusshell sync` | `~/.config` → repo |
| `fanusshell backup --list` | yedekleri listele |
| `fanusshell restore` | en son yedeğe dön |
| `fanusshell restore 2026-12-13_18-30-00` | belirli yedeğe dön |
| `fanusshell restore original` | Fanusshell öncesi hale dön |
| `fanusshell wallpaper <dosya\|random>` | duvar kağıdı + tema |
| `fanusshell menu` | güç menüsü |
| `fanusshell lock [test\|preview]` | animasyonlu kilit ekranı |
| `fanusshell lang [tr\|en\|auto]` | arayüz dili |
| `fanusshell starship [wire\|unwire\|status]` | starship prompt'unu kabuğa bağla / çıkar |
| `fanusshell night [on\|off\|toggle\|temp K]` | gece ışığı (1000–6500 K) |
| `fanusshell shot <region\|screen>` | ekran görüntüsü |
| `fanusshell record [region\|screen\|stop]` | ekran kaydını başlat ya da durdur |
| `fanusshell suspend` | kilitle ve uyu |
| `fanusshell sddm <preview\|install\|remove>` | giriş ekranı teması |

### Wallpaper Engine

`linux-wallpaperengine` kullanıyorsan `awww` yerine onu seç:

```bash
fanusshell wallpaper wpe <workshop-id>
```

Seçim hatırlanır ve her oturum açılışında geri gelir. Renkler sahnenin önizleme
resminden üretilir. `~/.config/hypr/scripts/wpe-auto-pause.py` varsa o da
başlatılır. Düz bir resim seçince Wallpaper Engine kapanır.

`fanusshell wallpaper random` resimleri `~/Pictures/Wallpapers` klasöründen seçer;
`Super+Shift+W` için oraya birkaç resim koy.

Yedekler `~/.local/share/fanusshell-backups/YYYY-MM-DD_HH-MM-SS/` altında; en yeni 5
tanesi tutulur. `~/.local/share/fanusshell-original/` döndürmeye girmez.

Hyprland açılmazsa TTY'den (Ctrl+Alt+F3): `~/Fanusshell/scripts/restore.sh original`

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
| `Super+Shift+R` / `Super+Alt+R` | Alan / ekran kaydı; aynı tuş durdurur |

Güç menüsünde: `← →` seç, `Enter` uygula, `Esc` kapat, harfler `K Y U O L`.
Kapat, yeniden başlat ve oturumu kapat ikinci kez onay ister.

## Kabuk

- **Hızlı ayarlar:** imleci sağ alt köşeye götür ya da `Super+A`. Wi-Fi,
  Bluetooth, uyanık tut, rahatsız etme, ses, parlaklık, medya ve bildirimler.
  Pil yüzdesi tarihin yanında durur; ses kaydırıcısının yanındaki düğme ses çıkışını
  (hoparlör, kulaklık) seçer.
  **Arka planda** bölümü tepsi simgesi olan uygulamaları gösterir: sol tık açar,
  sağ tık menüsünü (Çıkış vb.) getirir. Kabuk başladığında zaten açık olan bir
  uygulama, görünmesi için yeniden başlatılmayı isteyebilir.
- **Dock:** imleci alt kenarın ortasına götür; boş çalışma alanında hep görünür.
- **Başlatıcı:** `Super+Space` ya da dock'taki ilk düğme. Yaz, `Enter`.
- **Widget'lar:** masaüstünde durur, pencerelerin altında kalır (aşağıya bak).
- **Pano:** `Super+V`. `cliphist` ve `wl-clipboard` gerekir.
- **Gösterge:** ses ya da parlaklık değişince sağ kenarda belirir.
- **Kilit ekranı:** animasyonlu kilit (aşağıda); yedeği `hypr/hyprlock.conf`.

Bildirimleri kabuk kendisi gösterir; yanında `mako`/`dunst` çalıştırma.

Bildirim kartında uygulama simgesi (yoksa baş harfi), ne kadar önce geldiği ve kalan süreyi
gösteren bir çubuk var; fare kartın üstündeyken süre durur. Karta tıklamak uygulamanın varsayılan
eylemini çalıştırır (örneğin indirilen dosyayı açar) ve kartı kapatır; ✕ hiçbir şey yapmadan
kapatır. Kritik bildirimler kırmızıdır ve sen kapatana kadar kalır. Kendi betiklerinde
`notify-send -i glyph:battery_alert` ile Material Symbols simgesi kullanabilirsin.

## Dil

Arayüz sistem diline bakar: `tr_*` ise Türkçe, değilse İngilizce. Elle seçmek için:

```bash
fanusshell lang en     # tr | en | auto
```

Arayüz hemen değişir; giriş ekranı için `fanusshell sddm install`'ı tekrar çalıştır.

## Akıcılık

- Menülerin cam bulanıklığı arkadaki pencerelerden değil duvar kağıdından alınır
  (`hypr/rules.lua`, `xray`). Zayıf ekran kartında bu olmadan animasyonlar 30 kareye düşüyor.
- Wallpaper Engine sahnesi 30 karede çalışır. Menüler takılırsa düşür, sonra duvar
  kağıdını yeniden seç: `echo 15 > ~/.local/state/fanusshell/wpe-fps`
- Ayarlar penceresinin açılışı zayıf donanımda hâlâ 30 kare.

## Gece ışığı, ekran görüntüsü ve kaydı

- **Gece ışığı:** hızlı ayarlar ya da `Super+I` → **Güç ve Ekran** (hafif, orta, güçlü).
  Açık bırakırsan bir sonraki oturumda geri gelir. `hyprsunset` gerekir.
- **Ekran görüntüsü:** alan panoya, tam ekran `~/Pictures/Screenshots` klasörüne gider;
  bildirimde resmi görünür.
- **Ekran kaydı:** `~/Videos/Recordings`, sessiz. Hızlı ayarlarda karosu da var.
  `wf-recorder` gerekir.
- **Düşük pil:** pildeyken %20'de bir uyarı, %10'da acil uyarı.

## Testler

```bash
tests/run.sh
```

Geçici bir ev klasöründe sahte sistem komutlarıyla çalışır, ekranda bir şey açmaz.
GitHub her push ve pull request'te bunları ve shellcheck'i çalıştırır. Arka plan
uygulamaları testi ayrıca `dbus` ve `python-gobject` ister; yoksa atlanır.

## Masaüstü widget'ları

`Super+I` → **Widget'lar**: dokunarak ekle ya da kaldır. Masaüstünde sürükleyerek taşınır,
üzerine gelince çıkan çarpıyla kaldırılır.

Büyük saat, kurabiye saat, tarih, takvim, hava durumu, müzik çalar, pil, sistem,
zaman çizgisi, zamanlayıcı, not, ses ve ışık, hızlı anahtarlar, uygulamalar, Fanusshell maskotu.

- Durum `~/.config/fanusshell/widgets.json` dosyasında saklanır.
- Hava durumu yalnızca widget açık ve şehir yazılıyken `wttr.in`'e sorulur (30 dakikada bir).
- `qs ipc -c fanusshell call widgets toggle <kimlik>`, `... widgets reset` ve `... widgets timer <dakika>` de kullanılabilir.

## Dock uygulamaları

`Super+I` → **Dock**: uygulama ara ve ekle, çıkar, oklarla sırala. Liste
`~/.config/fanusshell/dock.json` dosyasında saklanır (en çok 14 uygulama).
Dock'ta imlecin altındaki simgeler dalga halinde büyür, adı görünür; açılan uygulamanın
simgesi penceresi gelene kadar zıplar.

Bildirimi yana çekerek silebilirsin; karta tıklamak varsayılan eylemini çalıştırır.

## Görev görünümü ve kısayol rehberi

- `Super+Tab`: 10 çalışma alanı ve pencere önizlemeleri. Tıkla git, sürükleyip başka
  alana taşı, orta tık ya da çarpıyla kapat; oklar, `1`-`0`, `Enter`, `Esc` de çalışır.
  Bazı pencerelerin önizlemesi alınamaz, yerlerine simge görünür.
- `Super+F1`: kısayol rehberi.

## Renk modu ve stili

`Super+I` → **Görünüm** → **Renk stili**: koyu/açık ve dokuz matugen stili
(`fanusshell wallpaper theme light scheme-expressive`). Yalnızca Fanusshell'in ve Hyprland'in
renklerini değiştirir.

## Giriş ekranı (SDDM)

```bash
fanusshell sddm preview   # pencerede dene
fanusshell sddm install   # kur ve etkinleştir (sudo)
fanusshell sddm remove    # kaldır, önceki tema geri gelir (sudo)
```

Kurulum o anki renkleri ve duvar kağıdını (Wallpaper Engine sahnesinden tek
kare) temaya gömer; duvar kağıdını değiştirince `install`'ı tekrar çalıştır.
Mevcut SDDM ayar dosyalarına dokunulmaz, yalnızca
`/etc/sddm.conf.d/zz-fanusshell.conf` eklenir. Gerekenler: `sddm`, `ttf-rubik-vf`.

## Animasyonlu kilit ekranı

```bash
fanusshell lock test      # kilitler; ne olursa olsun 30 sn sonra açılır
fanusshell lock preview   # kilitlemeden pencerede gösterir
fanusshell lock           # gerçek kilit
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

Balık kapüşonlu Fanusshell maskotu bu repo için çizilmiş özgün bir karakterdir
(`quickshell/fanusshell/assets/mascot.py` üretir). Kendi resmini kullanmak için
`~/.config/fanusshell/power.webp` ya da `power.gif` koy.

## Ayarlar penceresi

`Super+I` veya hızlı ayarlar paneli. Sayfalar: Ağ, Bluetooth, Ses, Görünüm (Wallpaper
Engine sahneleri, renk ve pencere stili), Widget'lar, Dock, Güç ve Ekran, Hakkında. Pencere stili seçimleri
`~/.config/hypr/look.lua` dosyasına yazılır; silersen varsayılanlara dönülür.

**Hakkında:** Ayarlar > Hakkında bu bilgisayarın modelini, adını, işlemcisini, belleğini, ekran kartını ve
sistemini listeler (`fanusshell sysinfo` aynısını JSON olarak basar; makinenin bildirmediği satırlar gizlenir).

**Güncelleme:** Ayarlar > Hakkında sayfası sürümü (`VERSION` dosyası) gösterir ve GitHub'da yayımlanmış
en son release'i denetler. Güncelle düğmesi (ya da `fanusshell update`) klonunu o release'e ileri sarar ve
kurucuyu çalıştırır; kurucu önce config'i doğrular ve yedekler, `fanusshell restore` ile geri dönülür.
Klonda kaydedilmemiş değişiklik ya da sana ait commit varsa hiçbir şey değiştirmeden durur. Yalnızca
release'ler kurulur, `main`'deki yayımlanmamış commit'ler asla.

## Kapsam dışı

Üst bar yoktur.

## Lisans

[MIT](LICENSE)
