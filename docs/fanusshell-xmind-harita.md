# Fanusshell v1.5.2

## Hyprland yapılandırması (hypr/)
- hyprland.lua (giriş noktası, sırayla require eder)
  - env.lua: ortam değişkenleri
  - monitors.lua: ekran kuralları
  - input.lua: klavye, fare, touchpad, hareketler
  - keybinds.lua: kısayollar ve uygulama adları
  - appearance.lua: boşluk, köşe, gölge, blur, renk
  - animations.lua: yay ve bezier eğrileri
  - rules.lua: pencere ve katman kuralları
  - autostart.lua: oturumla başlayanlar (qs -c fanusshell, vb.)
  - user.lua (kişisel, repoda yok; user.lua.example var)
- colors.lua / colors.json / hyprlock-colors.conf (matugen çıktıları)
- Kilit ve boşta
  - hyprlock.conf
  - hyprlock-colors.conf
  - hyprlock-lang.conf
  - hyprlock-wallpaper.conf
  - hypridle.conf
- matugen/
  - config.toml
  - templates: colors.lua, colors.json, hyprlock-colors.conf

## Quickshell arayüzü (quickshell/fanusshell/)
- shell.qml (giriş; tüm modülleri yükler)
- lock.qml (animasyonlu kilit ekranı)
- theme/Theme.qml (renk paleti, canlı güncellenir)
- assets/ (mascot.webp, mascot.py)
- services/ (singleton, ortak durum)
  - Prefs.qml: shell geneli tercihler
  - I18n.qml: dil (tr, en, auto)
  - Notifs.qml: bildirim sunucusu
  - ClipHistory.qml: pano geçmişi (cliphist)
  - DockPins.qml: dock'a sabitlenenler
  - NightLight.qml: gece ışığı durumu
  - Recorder.qml: ekran kaydı durumu
  - Widgets.qml: masaüstü widget durumu ve hava durumu
  - BatteryWatch.qml: düşük pil uyarısı (%20, %10)
- modules/
  - launcher/
    - Launcher.qml (Super+Space)
    - Overview.qml (Super+Tab, görev görünümü)
    - Cheatsheet.qml (Super+F1, kısayol rehberi)
  - quick/ (Super+A, sağ alt köşe)
    - QuickPanel.qml
    - QuickTile.qml
    - TrayStrip.qml (arka plan uygulamaları)
    - VolumeControl.qml (ses çıkışı seçici)
    - BatteryStatus.qml
  - notifications/
    - Popups.qml
    - NotificationCard.qml (ikon, süre, aciliyet, geri sayım çubuğu)
    - NotifLogic.js (saf yardımcılar)
  - clipboard/Clipboard.qml (Super+V)
  - osd/Osd.qml (ses ve parlaklık göstergesi)
  - dock/Dock.qml (alt dock)
  - powermenu/
    - PowerMenu.qml (Ctrl+Alt+Del)
    - PowerButton.qml
  - lock/
    - LockView.qml
    - LockAuth.qml (PAM)
    - PassShape.qml
  - desktop/ (masaüstü widget'ları)
    - DesktopWidgets.qml, WidgetFrame.qml
    - Saat: ClockWidget, AnalogWidget
    - Tarih: DateWidget, CalendarWidget
    - Sistem: SystemWidget, BatteryWidget, ProgressWidget
    - Medya ve ses: MediaWidget, SlidersWidget
    - Diğer: WeatherWidget, TimerWidget, NoteWidget, AppsWidget, TogglesWidget, MascotWidget
    - Yardımcılar: Glyph, Ring, RoundButton
  - settings/ (Super+I)
    - Settings.qml
    - Sayfalar: Appearance, Network, Bluetooth, Audio, Power, Dock, Widgets, About
    - Bileşenler: Page, Card, Chip, MSlider, MSwitch, SettingRow

## Komut satırı (scripts/ → fanusshell)
- Kurulum ve bakım
  - install.sh: repo → ~/.config (doğrula, yedekle, kopyala, etkinleştir)
  - deps.sh: bağımlılık kurulumu (Arch, Fedora, Ubuntu)
  - update.sh: en son GitHub release'ine güncelle (update check)
  - backup.sh: yedek al, listele (son 5 saklanır)
  - restore.sh: yedeğe veya original'e dön
  - sync.sh: ~/.config → repo
- Görünüm ve tema
  - wallpaper.sh: duvar kağıdı + matugen renkleri (awww/swww, Wallpaper Engine)
  - look.sh: pencere stili (look.lua)
  - lang.sh, i18n.sh: arayüz dili
  - sddm.sh: giriş ekranı teması
  - starship.sh: starship prompt bağlama
- Sistem
  - lock.sh: kilit ekranı (test, preview)
  - suspend.sh: kilitle ve uyu
  - night.sh: gece ışığı (hyprsunset)
  - capture.sh: ekran görüntüsü ve kaydı
  - sysinfo.sh: bilgisayar bilgisi (JSON, Hakkında sayfası)
- fanusshell: tek komutluk giriş, alt komutları yönlendirir

## Giriş ekranı ve kabuk (SDDM + starship)
- sddm/fanusshell/: Main.qml, Glass.qml, IconButton.qml, PassShape.qml, theme.conf, metadata.desktop
- starship/starship.toml

## Kısayollar (keybinds.lua → qs ipc)
- Arayüz: Super+Space (launcher), Super+A (hızlı ayarlar), Super+Tab (görev görünümü), Super+F1 (rehber), Super+V (pano), Super+I (ayarlar), Ctrl+Alt+Del / Super+Esc (güç menüsü)
- Uygulamalar: Super (tek başına) ve Super+T terminal, Super+W tarayıcı, Super+E dosyalar, Super+C editör, Super+M Spotify, Super+D Discord
- Pencere: Super+Q kapat, Super+F tam ekran, Super+Alt+Space yüzdür, Super+P sabitle, Super+J bölme
- Çalışma alanı: Super+1..0, +Alt taşı, +Shift sessiz taşı, Super+S özel alan
- Sistem: Super+L kilit, Super+Shift+L uyku, Super+Shift+W rastgele duvar kağıdı
- Yakalama: Super+Shift+S / Print ekran görüntüsü, Super+Shift+R / Super+Alt+R kayıt

## Duvar kağıdı ve renk akışı
- wallpaper.sh → awww (görüntü) + matugen (renk)
  - colors.lua → Hyprland
  - colors.json → Theme.qml
  - hyprlock-colors.conf → hyprlock
- wallpapers/default.jpg (make_default.py ile üretilir, ilk kurulum varsayılanı)

## Test ve CI (tests/)
- run.sh, lib.sh
- Kabuk testleri (test_*.sh): about_page, battery, capture, clipboard, deps, i18n, install_deps, install_reload, keybinds, keyboard, network_page, night, night_ui, notif_card, notif_logic, power_page, quick, recorder_ui, starship, suspend, sysinfo, tray, update, wallpaper_default, wallpaper_list, weather
- QML testleri (tests/qml/): her sayfa ve bileşen için; Check.js ortak yardımcı
- fake_tray.py: sahte tepsi simgesi
- .github/workflows/check.yml: her push ve PR'de shellcheck + testler (archlinux konteyneri)

## Dokümantasyon
- README.md, README.tr.md
- docs/install-fedora, install-ubuntu, install-other-distros (her biri tr + en)
- docs/superpowers/specs: notification-cards-design, update-button-design
- docs/superpowers/plans: notification-cards
- VERSION (tek sürüm kaynağı), LICENSE

## Sürüm geçmişi (son)
- 1.5.2: swww yedeği (awww yoksa), deps testi izolasyonu
- 1.5.1: kurulum bağımlılık kontrolü, Steam yolu, fork'tan güncelleme
- 1.5: Güncelle düğmesi, Hakkında sayfası, varsayılan duvar kağıdı, bildirim kartları, hızlı ayarlarda pil ve ses çıkışı, Fedora/Ubuntu desteği

## Planlama (burayı doldur)
- Yapılacak
- Devam eden
- Fikirler
- Bilinen sorunlar
